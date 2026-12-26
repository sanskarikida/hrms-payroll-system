"""Daily attendance upload.

Flow:  check every row  ->  save good rows + bad rows + batch record  ->  rebuild the monthly sheet and
payslips for the cycles that were touched  ->  write the audit line.  All of it in ONE transaction:
if any step fails, nothing is saved.
"""
import datetime as dt
import hashlib
from datetime import timedelta

from fastapi import HTTPException

from ..audit import write_audit
from ..db import connection, fetch_all, fetch_one

ALLOWED_STATUS = ("P", "LT", "WH", "HD", "AB", "WO", "PL", "HW")
REQUIRED_COLUMNS = ["emp_code", "date", "status"]

INSERT_DAILY = (
    "INSERT INTO att_emp_daily (emp_id, attendance_date, attendance_status, late_count, attendance_point, "
    "check_in, check_out, overtime_minutes, remarks, source_file_name, upload_batch_id) "
    "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)")
INSERT_ERROR = ("INSERT INTO att_upload_errors (batch_id, source_row_no, emp_code, error_code, message) "
                "VALUES (%s, %s, %s, %s, %s)")


def salary_month_of(day: dt.date) -> dt.date:
    """The payroll month a date belongs to: 21 Oct to 20 Nov belongs to November (2026-11-01)."""
    first = day.replace(day=1)
    return first if day.day <= 20 else (first + timedelta(days=32)).replace(day=1)


def cycle_end_of(day: dt.date) -> dt.date:
    return salary_month_of(day).replace(day=20)


def _marks(items) -> str:
    return ", ".join(["%s"] * len(items))


def validate_rows(rows: list, parse_date, parse_time, parse_int) -> dict:
    """rows = [(row_number, {column: text})]. Nothing is saved here."""
    codes = sorted({r["emp_code"] for _, r in rows if r.get("emp_code")})
    emp_map = {}
    if codes:
        found = fetch_all("SELECT emp_id, emp_code, first_working_day, last_working_day FROM mst_employees "
                          f"WHERE emp_code IN ({_marks(codes)})", tuple(codes))
        emp_map = {e["emp_code"]: e for e in found}
    locked = {r["payroll_month"] for r in fetch_all("SELECT payroll_month FROM pay_payroll_runs WHERE status = 'FINALIZED'")}
    today = dt.date.today()

    candidates, errors = [], []
    for number, r in rows:                                          # pass 1: each row on its own
        code = r.get("emp_code", "")

        def bad(error_code, message):
            errors.append({"row": number, "emp_code": code or None, "error_code": error_code, "message": message})

        if not code:
            bad("MISSING_EMP_CODE", "emp_code is empty"); continue
        emp = emp_map.get(code)
        if not emp:
            bad("INVALID_EMP", f"Employee code {code} does not exist"); continue
        try:
            day = parse_date(r.get("date", ""))
        except ValueError as e:
            bad("INVALID_DATE", str(e)); continue
        if day is None:
            bad("INVALID_DATE", "date is empty"); continue
        if day > today:
            bad("FUTURE_DATE", f"{day} is in the future"); continue
        if day < emp["first_working_day"]:
            bad("BEFORE_JOINING", f"{day} is before the joining date {emp['first_working_day']}"); continue
        if emp["last_working_day"] and day > emp["last_working_day"]:
            bad("AFTER_LEAVING", f"{day} is after the last working day {emp['last_working_day']}"); continue
        if salary_month_of(day) in locked:
            bad("MONTH_LOCKED", f"Payroll for {salary_month_of(day):%B %Y} is approved, so its attendance cannot change"); continue
        status = r.get("status", "").upper()
        if status not in ALLOWED_STATUS:
            bad("INVALID_STATUS", f"'{status}' is not one of {', '.join(ALLOWED_STATUS)}"); continue
        try:
            late = parse_int(r.get("late_count", ""), 0)
            overtime = parse_int(r.get("overtime_minutes", ""), 0)
        except ValueError as e:
            bad("INVALID_NUMBER", str(e)); continue
        if status == "LT" and late == 0:
            late = 1                                                # a late day is always one late mark
        try:
            check_in = parse_time(r.get("check_in", ""), day)
            check_out = parse_time(r.get("check_out", ""), day)
        except ValueError as e:
            bad("INVALID_TIME", str(e)); continue
        if check_in and check_out and check_out <= check_in:
            check_out += timedelta(days=1)                          # night shift: leaves after midnight
        candidates.append({"row": number, "emp_id": emp["emp_id"], "emp_code": code, "date": day, "status": status,
                           "late": late, "check_in": check_in, "check_out": check_out, "overtime": overtime,
                           "remarks": (r.get("remarks", "")[:300] or None)})

    existing = set()                                                # pass 2: duplicates
    if candidates:
        ids = sorted({c["emp_id"] for c in candidates})
        days = [c["date"] for c in candidates]
        for r in fetch_all("SELECT emp_id, attendance_date FROM att_emp_daily WHERE attendance_date BETWEEN %s AND %s "
                           f"AND emp_id IN ({_marks(ids)})", (min(days), max(days), *ids)):
            existing.add((r["emp_id"], r["attendance_date"]))
    seen, valid = set(), []
    for c in candidates:
        key = (c["emp_id"], c["date"])
        if key in seen:
            errors.append({"row": c["row"], "emp_code": c["emp_code"], "error_code": "DUPLICATE_IN_FILE",
                           "message": f"{c['emp_code']} appears more than once for {c['date']} in this file"}); continue
        seen.add(key)
        if key in existing:
            errors.append({"row": c["row"], "emp_code": c["emp_code"], "error_code": "DUPLICATE_IN_DB",
                           "message": f"Attendance for {c['emp_code']} on {c['date']} already exists. Correct it in MySQL Workbench."})
            continue
        valid.append(c)
    errors.sort(key=lambda e: e["row"])

    missing = []                                                    # employees with no row on a date of this file
    if valid:
        have = {(c["emp_id"], c["date"]) for c in valid} | existing
        everyone = fetch_all("SELECT emp_id, emp_code, full_name, first_working_day, last_working_day FROM mst_employees")
        for d in sorted({c["date"] for c in valid}):
            for e in everyone:
                if e["first_working_day"] <= d and (e["last_working_day"] is None or e["last_working_day"] >= d) \
                        and (e["emp_id"], d) not in have:
                    missing.append({"date": d.isoformat(), "emp_code": e["emp_code"], "full_name": e["full_name"]})
    return {"total": len(rows), "valid": valid, "errors": errors, "missing": missing}


def process_upload(rows: list, filename: str, content: bytes, user: dict, helpers: tuple) -> dict:
    parse_date, parse_time, parse_int = helpers
    file_hash = hashlib.sha256(content).hexdigest()
    prior = fetch_one("SELECT batch_id, status FROM att_upload_batches WHERE file_hash = %s", (file_hash,))
    if prior and prior["status"] in ("IMPORTED", "PARTIAL"):
        raise HTTPException(409, f"This exact file was already uploaded (batch {prior['batch_id']})")

    result = validate_rows(rows, parse_date, parse_time, parse_int)
    valid, errors = result["valid"], result["errors"]
    status = "FAILED" if not valid else ("PARTIAL" if errors else "IMPORTED")

    # points for each status come from the database function, so the rule is written in one place only
    point_row = fetch_one("SELECT " + ", ".join(f"fn_status_point('{s}') AS {s}" for s in ALLOWED_STATUS))
    pairs = sorted({(c["emp_id"], cycle_end_of(c["date"])) for c in valid})
    username = user["username"]

    with connection(username, autocommit=False) as conn:
        try:
            with conn.cursor() as cur:
                if prior:                                           # an earlier FAILED upload of the same file is replaced
                    cur.execute("DELETE FROM att_upload_errors WHERE batch_id = %s", (prior["batch_id"],))
                    cur.execute("DELETE FROM att_upload_batches WHERE batch_id = %s", (prior["batch_id"],))
                cur.execute("INSERT INTO att_upload_batches (file_name, file_hash, uploaded_by, total_rows, valid_rows, "
                            "invalid_rows, status) VALUES (%s, %s, %s, %s, %s, %s, %s)",
                            (filename[:200], file_hash, user["user_id"], result["total"], len(valid), len(errors), status))
                batch_id = cur.lastrowid
                cur.execute("SET @skip_auto_refresh = 1")           # one refresh per employee and cycle (below), not one per row
                if valid:
                    cur.executemany(INSERT_DAILY, [
                        (c["emp_id"], c["date"], c["status"], c["late"], point_row[c["status"]], c["check_in"],
                         c["check_out"], c["overtime"], c["remarks"], filename[:200], batch_id) for c in valid])
                if errors:
                    cur.executemany(INSERT_ERROR, [(batch_id, e["row"], e["emp_code"], e["error_code"], e["message"][:300])
                                                   for e in errors])
                cur.execute("SET @skip_auto_refresh = 0")
                for emp_id, cycle_end in pairs:                     # monthly sheet + payslip for every touched cycle
                    cur.execute("CALL sp_refresh_cycle(%s, %s)", (emp_id, cycle_end))
                write_audit(cur, "att_upload_batches", batch_id, "UPLOAD", None, {
                    "file": filename, "status": status, "rows_in_file": result["total"], "rows_saved": len(valid),
                    "rows_rejected": len(errors),
                    "cycles_rebuilt": sorted({c.isoformat() for _, c in pairs}), "employee_cycles_rebuilt": len(pairs)}, username)
            conn.commit()
        except Exception:
            conn.rollback()
            raise

    return {"batch_id": batch_id, "status": status, "total_rows": result["total"], "imported_rows": len(valid),
            "rejected_rows": len(errors), "errors": errors[:500],
            "cycles_rebuilt": sorted({c.isoformat() for _, c in pairs}),
            "missing_count": len(result["missing"]), "missing_employees": result["missing"][:200]}
