"""Upload new employees (CSV) into the employee master table."""
from fastapi import APIRouter, Depends, File, HTTPException, UploadFile

from ..config import settings
from ..csv_utils import parse_date, parse_decimal, read_csv_upload
from ..deps import require_roles
from ..services import employee_upload

router = APIRouter(prefix="/api/v1/employees", tags=["3. Upload new employees (CSV)"])


@router.post("/upload", summary="Upload a CSV of NEW employees (ADMIN and HR)")
async def upload_new_employees(file: UploadFile = File(..., description="CSV file, see sample_files/employees_new_sample.csv"),
                               user: dict = Depends(require_roles("ADMIN", "HR"))):
    """New people only. If an emp_code, Aadhaar number or e-mail already exists, that row is an error (edit existing employees
    in MySQL Workbench). The **whole file is checked first**: if any row has an error nothing is saved, and you get the list of errors.

    Required columns: `emp_code, aadhar_id, full_name, contact_primary, email_id, dep_id, first_working_day`.
    Optional columns: `birth_date, gender, contact_secondary, address, designation_id, reporting_manager_code, reporting_manager_id,
    employment_type, work_location, emp_status, base_gross_salary, basic_salary`.

    Put a manager above the people who report to him or her. The file limit is set in the .env file (default 500 rows).
    """
    _, rows = await read_csv_upload(file, employee_upload.REQUIRED_COLUMNS, settings.employee_upload_max_rows, settings.upload_max_mb)
    clean, errors = employee_upload.validate_employees(rows, parse_date, parse_decimal)
    if errors:
        raise HTTPException(status_code=422, detail={
            "message": f"Nothing was saved. {len(errors)} row(s) have errors. Fix them and upload again.",
            "errors": errors[:500]})
    saved = employee_upload.insert_employees(clean, file.filename or "upload.csv", user)
    return {"employees_added": len(saved), "employees": saved}
