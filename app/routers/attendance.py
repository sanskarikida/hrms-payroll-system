"""Daily attendance upload (CSV) and the monthly attendance sheet download (CSV)."""
import datetime as dt
from typing import Optional

from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile

from ..audit import write_audit
from ..config import settings
from ..csv_utils import csv_response, parse_date, parse_int, parse_time, read_csv_upload
from ..db import connection, fetch_all
from ..deps import get_current_user, require_roles, scope_clause
from ..services import attendance_upload

router = APIRouter(prefix="/api/v1/attendance", tags=["2. Attendance"])

MONTH_PATTERN = r"^\d{4}-(0[1-9]|1[0-2])$"
MONTH_HELP = "Payroll month as YYYY-MM: the month the cycle ENDS in. 21 Oct to 20 Nov 2026 is 2026-11."

SHEET_COLUMNS = ["cycle_name", "cycle_start_date", "cycle_end_date", "emp_id", "emp_code", "full_name", "dept_name",
                 "calendar_days", "present_days", "half_days", "late_marks", "late_deduction_days", "absent_days",
                 "weekly_off_days", "worked_holiday_days", "paid_leave_opening", "paid_leave_credit", "paid_leave_used",
                 "paid_leave_closing", "actual_present_days", "final_payable_days", "overtime_minutes"]


def _log_download(username: str, record_id: Optional[int], details: dict) -> None:
    """Helper to write an attendance download event into sec_audit_log."""
    with connection(app_user=username) as conn, conn.cursor() as cur:
        write_audit(
            cur=cur,
            table_name="att_emp_monthly",
            record_id=record_id,
            action="DOWNLOAD",
            old_value=None,
            new_value=details,
            username=username,
        )


@router.post("/upload", summary="Upload the daily attendance CSV (ADMIN and HR)")
async def upload_daily_attendance(file: UploadFile = File(..., description="CSV file, see sample_files/attendance_sample.csv"),
                                  user: dict = Depends(require_roles("ADMIN", "HR"))):
    """Required columns: `emp_code, date, status`. Optional: `late_count, check_in, check_out, overtime_minutes, remarks`.

    Status is one of **P** present, **LT** late, **WH** work from home, **HD** half day, **AB** absent, **WO** weekly off,
    **PL** paid leave, **HW** worked on a weekly off or holiday. Give a row for every employee for every date, including WO, PL and AB.

    Good rows are saved; bad rows are listed in the answer and stored in `att_upload_errors`. A day that already exists is never
    overwritten (correct it in MySQL Workbench). The same file cannot be uploaded twice. After saving, the monthly sheet and the
    payslips of every cycle in the file are rebuilt automatically, in the same step."""
    content, rows = await read_csv_upload(file, attendance_upload.REQUIRED_COLUMNS,
                                          settings.attendance_upload_max_rows, settings.upload_max_mb)
    return attendance_upload.process_upload(rows, file.filename or "upload.csv", content, user,
                                            (parse_date, parse_time, parse_int))


@router.get("/monthly/download", summary="Download the monthly attendance sheet as CSV")
def download_monthly_attendance(
        payroll_month: Optional[str] = Query(None, pattern=MONTH_PATTERN, description=MONTH_HELP),
        emp_id: Optional[int] = Query(None, ge=1, description="Leave empty for ALL employees"),
        user: dict = Depends(get_current_user)):
    """Give a payroll month (all employees, or one with `emp_id`), or only an `emp_id` (all that employee's months).
    ADMIN and HR see everyone. A MANAGER sees their own team. An EMPLOYEE sees only themselves."""
    if payroll_month is None and emp_id is None:
        raise HTTPException(400, "Give a payroll_month, an emp_id, or both")
    where, params = scope_clause(user, "e")
    sql = ("SELECT m.cycle_name, m.cycle_start_date, m.cycle_end_date, e.emp_id, e.emp_code, e.full_name, d.dept_name, "
           "m.calendar_days, m.present_days, m.half_days, m.late_marks, m.late_deduction_days, m.absent_days, "
           "m.weekly_off_days, m.worked_holiday_days, m.paid_leave_opening, m.paid_leave_credit, m.paid_leave_used, "
           "m.paid_leave_closing, m.actual_present_days, m.final_payable_days, m.overtime_minutes "
           "FROM att_emp_monthly m JOIN mst_employees e ON e.emp_id = m.emp_id JOIN mst_departments d ON d.dep_id = m.dep_id "
           f"WHERE {where}")
    args = list(params)
    if payroll_month:
        first = dt.date.fromisoformat(payroll_month + "-01")
        sql += " AND m.cycle_end_date >= %s AND m.cycle_end_date <= LAST_DAY(%s)"; args += [first, first]
    if emp_id:
        sql += " AND m.emp_id = %s"; args.append(emp_id)
    rows = fetch_all(sql + " ORDER BY m.cycle_end_date, e.emp_code", tuple(args))

    _log_download(
        username=user["username"],
        record_id=emp_id,
        details={"report": "monthly_attendance", "payroll_month": payroll_month, "emp_id": emp_id, "rows_exported": len(rows)},
    )

    name = "attendance_monthly_" + "_".join(x for x in (payroll_month, f"emp{emp_id}" if emp_id else None) if x) + ".csv"
    return csv_response(name, SHEET_COLUMNS, rows)
