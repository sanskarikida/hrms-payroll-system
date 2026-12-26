"""Upload NEW employees into mst_employees.

Rules: new people only (an existing emp_code, Aadhaar or e-mail is an error; edit those in MySQL Workbench).
The WHOLE file is checked first. If even one row has an error, nothing is saved, so you never end up with a
half-loaded file. Rows must be in order: a manager listed in the file must come before the people who report to him or her.
"""
import re

from ..audit import write_audit
from ..db import connection, fetch_all

REQUIRED_COLUMNS = ["emp_code", "aadhar_id", "full_name", "contact_primary", "email_id", "dep_id", "first_working_day"]
GENDERS = ("MALE", "FEMALE", "OTHER")
TYPES = ("FULL_TIME", "PART_TIME", "CONTRACT", "INTERN")
STATUSES = ("PROBATION", "REGULAR")
EMAIL = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")

INSERT_EMPLOYEE = (
    "INSERT INTO mst_employees (emp_code, aadhar_id, full_name, birth_date, gender, contact_primary, contact_secondary, "
    "email_id, address, dep_id, designation_id, reporting_manager_id, employment_type, work_location, emp_status, "
    "first_working_day, base_gross_salary, basic_salary) "
    "VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)")


def _marks(items) -> str:
    return ", ".join(["%s"] * len(items))


def validate_employees(rows: list, parse_date, parse_decimal) -> tuple[list, list]:
    """Returns (clean rows, errors). Nothing is saved."""
    depts = {r["dep_id"] for r in fetch_all("SELECT dep_id FROM mst_departments WHERE is_active = 'Y'")}
    desigs = {r["designation_id"] for r in fetch_all("SELECT designation_id FROM mst_designations WHERE is_active = 'Y'")}

    codes = sorted({r["emp_code"] for _, r in rows if r.get("emp_code")})
    aadhars = sorted({r["aadhar_id"] for _, r in rows if r.get("aadhar_id")})
    emails = sorted({r["email_id"].lower() for _, r in rows if r.get("email_id")})
    mgr_codes = sorted({r["reporting_manager_code"] for _, r in rows if r.get("reporting_manager_code")})
    mgr_ids = sorted({int(r["reporting_manager_id"]) for _, r in rows if r.get("reporting_manager_id", "").isdigit()})

    taken_code, taken_aadhar, taken_email, mgr_by_code, mgr_by_id = set(), set(), set(), {}, set()
    if codes or aadhars or emails:
        for e in fetch_all(
                "SELECT emp_code, aadhar_id, email_id FROM mst_employees WHERE "
                f"emp_code IN ({_marks(codes or ['-'])}) OR aadhar_id IN ({_marks(aadhars or ['-'])}) "
                f"OR LOWER(email_id) IN ({_marks(emails or ['-'])})", (*(codes or ['-']), *(aadhars or ['-']), *(emails or ['-']))):
            taken_code.add(e["emp_code"]); taken_aadhar.add(e["aadhar_id"]); taken_email.add(e["email_id"].lower())
    if mgr_codes or mgr_ids:
        for e in fetch_all("SELECT emp_id, emp_code FROM mst_employees WHERE "
                           f"emp_code IN ({_marks(mgr_codes or ['-'])}) OR emp_id IN ({_marks(mgr_ids or [0])})",
                           (*(mgr_codes or ['-']), *(mgr_ids or [0]))):
            mgr_by_code[e["emp_code"]] = e["emp_id"]; mgr_by_id.add(e["emp_id"])

    clean, errors = [], []
    seen_code, seen_aadhar, seen_email = set(), set(), set()
    for number, r in rows:
        problems = []
        code = r.get("emp_code", "")

        def need(cond, text):
            if not cond:
                problems.append(text)

        need(0 < len(code) <= 30, "emp_code must be 1 to 30 characters")
        need(code not in taken_code, f"emp_code {code} already exists")
        need(code not in seen_code, f"emp_code {code} appears twice in this file")
        aad = r.get("aadhar_id", "")
        need(re.fullmatch(r"\d{12}", aad) is not None, "aadhar_id must be exactly 12 digits")
        need(aad not in taken_aadhar and aad not in seen_aadhar, "this aadhar_id already exists")
        name = r.get("full_name", "")
        need(0 < len(name) <= 150, "full_name must be 1 to 150 characters")
        need(re.fullmatch(r"\d{10,15}", r.get("contact_primary", "")) is not None, "contact_primary must be 10 to 15 digits")
        sec = r.get("contact_secondary", "")
        need(sec == "" or re.fullmatch(r"\d{10,15}", sec) is not None, "contact_secondary must be 10 to 15 digits")
        mail = r.get("email_id", "").lower()
        need(EMAIL.match(mail) is not None and len(mail) <= 150, "email_id is not a valid e-mail")
        need(mail not in taken_email and mail not in seen_email, "this email_id already exists")
        gender = r.get("gender", "").upper()
        need(gender == "" or gender in GENDERS, f"gender must be one of {', '.join(GENDERS)}")
        etype = (r.get("employment_type", "") or "FULL_TIME").upper()
        need(etype in TYPES, f"employment_type must be one of {', '.join(TYPES)}")
        status = (r.get("emp_status", "") or "PROBATION").upper()
        need(status in STATUSES, f"emp_status must be one of {', '.join(STATUSES)} for a new employee")
        dep_text = r.get("dep_id", "")
        need(dep_text.isdigit() and int(dep_text) in depts, "dep_id does not exist or is not active")
        des_text = r.get("designation_id", "")
        need(des_text == "" or (des_text.isdigit() and int(des_text) in desigs), "designation_id does not exist or is not active")
        try:
            birth = parse_date(r.get("birth_date", ""))
        except ValueError as e:
            birth = None; problems.append(f"birth_date: {e}")
        try:
            join = parse_date(r.get("first_working_day", ""))
            need(join is not None, "first_working_day is required")
        except ValueError as e:
            join = None; problems.append(f"first_working_day: {e}")
        try:
            gross = parse_decimal(r.get("base_gross_salary", ""))
            basic = parse_decimal(r.get("basic_salary", ""))
            need(basic <= gross, "basic_salary cannot be more than base_gross_salary")
        except ValueError as e:
            gross = basic = None; problems.append(str(e))

        manager = None                                           # a manager: by id, or by code (in the database or earlier in this file)
        mid, mcode = r.get("reporting_manager_id", ""), r.get("reporting_manager_code", "")
        if mid:
            if mid.isdigit() and int(mid) in mgr_by_id:
                manager = ("id", int(mid))
            else:
                problems.append("reporting_manager_id does not exist")
        elif mcode:
            if mcode in mgr_by_code:
                manager = ("id", mgr_by_code[mcode])
            elif mcode in seen_code:
                manager = ("code", mcode)
            else:
                problems.append(f"reporting_manager_code {mcode} is not in the database or above this row in the file")
            need(mcode != code, "an employee cannot report to himself or herself")

        seen_code.add(code); seen_aadhar.add(aad); seen_email.add(mail)
        if problems:
            errors.append({"row": number, "emp_code": code or None, "message": "; ".join(problems)})
        else:
            clean.append({"row": number, "emp_code": code, "aadhar_id": aad, "full_name": name, "birth_date": birth,
                          "gender": gender or None, "contact_primary": r["contact_primary"], "contact_secondary": sec or None,
                          "email_id": r["email_id"], "address": r.get("address", "")[:500] or None, "dep_id": int(dep_text),
                          "designation_id": int(des_text) if des_text else None, "manager": manager, "employment_type": etype,
                          "work_location": r.get("work_location", "")[:100] or None, "emp_status": status,
                          "first_working_day": join, "gross": gross, "basic": basic})
    return clean, errors


def insert_employees(clean: list, filename: str, user: dict) -> list:
    """Saves all rows in one transaction. The audit trigger on mst_employees writes one audit line per employee."""
    username = user["username"]
    saved, ids_by_code = [], {}
    with connection(username, autocommit=False) as conn:
        try:
            with conn.cursor() as cur:
                for c in clean:
                    manager_id = None
                    if c["manager"]:
                        manager_id = c["manager"][1] if c["manager"][0] == "id" else ids_by_code[c["manager"][1]]
                    cur.execute(INSERT_EMPLOYEE, (c["emp_code"], c["aadhar_id"], c["full_name"], c["birth_date"], c["gender"],
                                                  c["contact_primary"], c["contact_secondary"], c["email_id"], c["address"],
                                                  c["dep_id"], c["designation_id"], manager_id, c["employment_type"],
                                                  c["work_location"], c["emp_status"], c["first_working_day"],
                                                  c["gross"], c["basic"]))
                    emp_id = cur.lastrowid
                    ids_by_code[c["emp_code"]] = emp_id
                    cur.execute("INSERT INTO acc_employee_statutory (emp_id) VALUES (%s)", (emp_id,))
                    saved.append({"emp_id": emp_id, "emp_code": c["emp_code"], "full_name": c["full_name"]})
                write_audit(cur, "emp_create", "bulk upload", "UPLOAD", None,
                            {"file": filename, "employees_added": len(saved), "emp_codes": [s["emp_code"] for s in saved]}, username)
            conn.commit()
        except Exception:
            conn.rollback()
            raise
    return saved
