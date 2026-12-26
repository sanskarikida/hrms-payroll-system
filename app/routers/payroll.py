"""Payroll downloads (CSV). Only ADMIN and HR."""
import datetime as dt
from typing import Optional

from fastapi import APIRouter, Depends, Query

from ..audit import write_audit
from ..csv_utils import csv_response
from ..db import connection, fetch_all # Check app/db.py if this is named get_connection
from ..deps import require_roles

router = APIRouter(prefix="/api/v1/payroll", tags=["4. Payroll downloads"])
MONTH_PATTERN = r"^\d{4}-(0[1-9]|1[0-2])$"
MONTH_HELP = "Payroll month as YYYY-MM (the month the 21st-to-20th cycle ENDS in). 21 Oct to 20 Nov 2026 is 2026-11."

COLUMNS = ["payroll_month", "cycle_name", "cycle_start_date", "cycle_end_date", "emp_id", "emp_code", "full_name", "dept_name",
           "gross_salary", "basic_salary", "working_days", "payable_days", "lop_days", "earned_gross", "earned_basic",
           "overtime_amount", "incentive_amount", "bonus_amount", "adjustment_amount", "total_earnings",
           "pf_percent", "pf_amount", "pt_amount", "tds_percent", "tds_amount", "penalty_amount", "advance_deduction",
           "insurance_deduction", "other_deduction", "total_deductions", "net_salary", "status", "remarks"]

BASE_SQL = (
    "SELECT a.salary_month AS payroll_month, m.cycle_name, m.cycle_start_date, m.cycle_end_date, e.emp_id, e.emp_code, "
    "e.full_name, d.dept_name, a.gross_salary, a.basic_salary, a.working_days, a.payable_days, a.lop_days, a.earned_gross, "
    "a.earned_basic, a.overtime_amount, a.incentive_amount, a.bonus_amount, a.adjustment_amount, a.total_earnings, "
    "a.pf_percent, a.pf_amount, a.pt_amount, a.tds_percent, a.tds_amount, a.penalty_amount, a.advance_deduction, "
    "a.insurance_deduction, a.other_deduction, a.total_deductions, a.net_salary, a.status, a.remarks "
    "FROM acc_emp_accounts a JOIN mst_employees e ON e.emp_id = a.emp_id "
    "LEFT JOIN att_emp_monthly m ON m.att_month_id = a.att_month_id "
    "LEFT JOIN mst_departments d ON d.dep_id = COALESCE(m.dep_id, e.dep_id) ")


def _log_download(username: str, record_id: Optional[int], details: dict) -> None:
    """Helper to write a download event into sec_audit_log."""
    with connection(app_user=username) as conn, conn.cursor() as cur:
        write_audit(
            cur=cur,
            table_name="monthly_payroll",
            record_id=record_id,
            action="DOWNLOAD",
            old_value=0,
            new_value=details,
            username=username,
        )

       


@router.get("/monthly/download", summary="Download the payroll of ALL employees for one payroll month (CSV)")
def download_payroll_month(payroll_month: str = Query(..., pattern=MONTH_PATTERN, description=MONTH_HELP),
                           user: dict = Depends(require_roles("ADMIN", "HR","GN MANAGER"))):
    first = dt.date.fromisoformat(payroll_month + "-01")
    rows = fetch_all(BASE_SQL + "WHERE a.salary_month = %s ORDER BY d.dept_name, e.emp_code", (first,))
    
    _log_download(
        username=user["username"],
        record_id=None,
        details={"report": "monthly_payroll", "payroll_month": payroll_month, "rows_exported": len(rows)},
    )
    return csv_response(f"payroll_{payroll_month}.csv", COLUMNS, rows)


@router.get("/employees/download", summary="Download acc_emp_accounts for each employee, month by month (CSV)")
def download_employee_payroll(
        emp_id: Optional[int] = Query(None, ge=1, description="One employee. Leave empty for ALL employees"),
        from_month: Optional[str] = Query(None, pattern=MONTH_PATTERN, description="First payroll month, YYYY-MM"),
        to_month: Optional[str] = Query(None, pattern=MONTH_PATTERN, description="Last payroll month, YYYY-MM"),
        user: dict = Depends(require_roles("ADMIN", "HR"))):
    """One row per employee per payroll month, oldest month first. Use from_month and to_month to limit the months."""
    where, args = ["1 = 1"], []
    if emp_id:
        where.append("a.emp_id = %s"); args.append(emp_id)
    if from_month:
        where.append("a.salary_month >= %s"); args.append(dt.date.fromisoformat(from_month + "-01"))
    if to_month:
        where.append("a.salary_month <= %s"); args.append(dt.date.fromisoformat(to_month + "-01"))
    rows = fetch_all(BASE_SQL + "WHERE " + " AND ".join(where) + " ORDER BY e.emp_code, a.salary_month", tuple(args))
    
    _log_download(
        username=user["username"],
        record_id=emp_id,
        details={"report": "employee_payroll", "emp_id": emp_id, "from_month": from_month, "to_month": to_month, "rows_exported": len(rows)},
    )
    name = "payroll_by_employee" + (f"_emp{emp_id}" if emp_id else "_all") + ".csv"
    return csv_response(name, COLUMNS, rows)

