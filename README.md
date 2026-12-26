# End-to-End HRMS & Payroll Automation System (MySQL 8.0 + FastAPI)

An automated Human Resource Management and Payroll system built with **MySQL 8.0** and **Python (FastAPI)**. Designed to replace manual spreadsheet processing, this system automates a **21st-to-20th payroll cycle**, enforces strict bulk CSV validation, provides Role-Based Access Control (RBAC), and maintains a full database-level audit trail ready for BI reporting.

---

## System Architecture & Data Flow

```text
[ New Employees ] ──> FastAPI CSV Upload / Workbench ──> mst_employees + acc_employee_statutory
                                                                 │
[ Daily Attendance ] ─> FastAPI CSV Upload ─────────────> att_emp_daily
                                                                 │
                                           (MySQL Trigger -> sp_refresh_cycle)
                                                                 ▼
[ Monthly Sheet ] <────────────────────────────────────── att_emp_monthly (Payable days, Leave balance, Late rules)
                                                                 │
                                                      (Auto-recalculation)
                                                                 ▼
[ Payslip Account ] <──────────────────────────────────── acc_emp_accounts (Earned Gross, PF, Incentives, TDS, Net)
                                                                 │
                                                   (CALL sp_approve_payroll)
                                                                 ▼
[ Locked Payroll ] ──> Excel-Safe CSV Exports (API) & KPI Views (Power BI)
```

---

## Key Business Logic & Automation

- **21st-to-20th Salary Cycle:** Every payroll cycle runs from the 21st of the previous month to the 20th of the current month (e.g., Oct 21 – Nov 20 is tracked as `2026-11`).
- **Event-Driven Recalculation:** Any `INSERT`, `UPDATE`, or `DELETE` on `att_emp_daily` (via API or MySQL Workbench) automatically invokes `sp_refresh_cycle`, updating payable days, leave balances, and net salary without manual intervention.
- **Attendance & Leave Policy:**
  - **Codes:** `P` (Present), `LT` (Late), `WH` (Work From Home), `HD` (Half Day), `AB` (Absent), `WO` (Paid Weekly Off), `PL` (Paid Leave), `HW` (Holiday/Weekly Off Worked — paid at 2x).
  - **Late Deduction:** Every 4 late marks deduct 0.5 payable days (configurable in `sec_system_settings`).
  - **Paid Leave Accrual:** Employees earn 1 paid leave per cycle; the leave year resets on April 1 with no carry-forward.
- **Payroll Finalization & Locking:** Running `sp_approve_payroll` locks the cycle (`FINALIZED`). Database triggers block retroactive changes to locked attendance or payslips; any post-approval adjustments are handled via `adjustment_amount` in the next cycle.

---

## Complete Database Objects (MySQL 8.0)

### 1. Tables by Module

| Module | Table Name | Purpose |
|---|---|---|
| **Master** | `mst_employees` | Core employee master, hierarchy (`reporting_manager_id`), and salary structure |
| **Master** | `mst_departments` | Department master and team leader mapping |
| **Master** | `mst_designations` | Job roles and designation master |
| **Attendance** | `att_emp_daily` | Daily attendance logs, check-in/out times, late counts, and overtime |
| **Attendance** | `att_emp_monthly` | Cycle-wise aggregated attendance, leave balances, and final payable days |
| **Attendance** | `att_upload_batches` | Tracks uploaded CSV files, row counts, and prevents duplicate file uploads |
| **Attendance** | `att_upload_errors` | Stores rejected CSV rows with validation error codes and reasons |
| **Payroll** | `pay_payroll_runs` | Monthly payroll run headers and approval status (`DRAFT` / `FINALIZED`) |
| **Payroll** | `acc_emp_accounts` | Employee monthly payslips (earned gross, PF, incentives, TDS, net salary) |
| **Payroll** | `acc_employee_statutory` | Employee-level PF applicability and statutory flags |
| **Security** | `sec_system_users` | API login accounts, RBAC roles, bcrypt password hashes, and lockout state |
| **Security** | `sec_system_settings` | Configurable business rules (e.g., `LATE_MARKS_PER_HALF_DAY`, `PF_EMPLOYEE_RATE`) |
| **Security** | `sec_audit_log` | Complete audit trail of row-level changes (`old_value`, `new_value`, `created_by`) |

### 2. Stored Procedures & Functions

| Object Name | Type | Description |
|---|---|---|
| `sp_refresh_cycle(emp_id, date)` | Stored Procedure | Rebuilds `att_emp_monthly` and `acc_emp_accounts` for the cycle containing `date` and cascades leave balance updates to subsequent cycles |
| `sp_refresh_cycle_one(emp_id, cycle_end)` | Stored Procedure | Core calculation engine that computes payable days, earned salary, and PF for a single cycle |
| `sp_approve_payroll(run_id, user_id)` | Stored Procedure | Approves and locks a monthly payroll run (`FINALIZED`), preventing further edits |
| `fn_status_point(status)` | Scalar Function | Returns payable day weight for each attendance status (`P/LT/WH/PL/HW = 1.0`, `HD = 0.5`, `AB/WO = 0.0`) |

### 3. Triggers, Views & Scheduled Events
- **Automated Refresh Triggers (`att_emp_daily`):** `AFTER INSERT`, `AFTER UPDATE`, and `AFTER DELETE` triggers automatically call `sp_refresh_cycle` so monthly sheets and payslips stay in sync.
- **Payslip Calculation & Lock Triggers (`acc_emp_accounts`):**
  - `BEFORE UPDATE` trigger recalculates `total_earnings`, `total_deductions`, and `net_salary` whenever incentives, TDS, or adjustments are entered.
  - Protection trigger blocks edits to `FINALIZED` payslips and attendance in approved cycles.
- **Audit Logging Triggers:** Captures all changes on `mst_employees` (with Aadhaar masking), `att_emp_daily`, and `acc_emp_accounts` into `sec_audit_log` using `@current_user_id`.
- **Reporting Views:** `vw_monthly_sheet` (and Power BI KPI views) expose clean, joined cycle attendance and payroll metrics for reporting.
- **Scheduled Maintenance Event:** Daily MySQL Event (`event_scheduler = ON`) purges `sec_audit_log` entries older than 60 days.

---

## REST API Endpoints (FastAPI)

| Method & Endpoint | Allowed Roles | Description |
|---|---|---|
| `POST /api/v1/auth/login` | Public (Active Users) | Authenticates user via bcrypt and issues a 60-minute JWT token |
| `GET /api/v1/auth/me` | Authenticated | Returns logged-in user's name, role, department, and token expiry |
| `POST /api/v1/attendance/upload` | `ADMIN`, `HR` | Validates daily attendance CSV, saves valid rows, logs errors, and refreshes cycles |
| `POST /api/v1/employees/upload` | `ADMIN`, `HR` | Atomic (all-or-nothing) bulk upload for up to 500 new employees |
| `GET /api/v1/attendance/monthly/download` | `ADMIN`, `HR`, `MANAGER`, `EMPLOYEE` | Exports monthly attendance sheet CSV (scoped by RBAC role) |
| `GET /api/v1/payroll/monthly/download` | `ADMIN`, `HR` | Exports consolidated monthly payroll CSV for all employees |
| `GET /api/v1/payroll/employees/download` | `ADMIN`, `HR` | Exports employee-wise payslip history across a selected month range |

---

## Repository Structure

```text
├── app/
│   ├── routers/          # FastAPI route handlers (auth, attendance, employees, payroll)
│   ├── services/         # CSV validation, cycle recalculations & business logic
│   ├── audit.py          # Passes API user context (@current_user_id) to MySQL
│   ├── config.py         # Environment & JWT settings
│   ├── csv_utils.py      # CSV parsing & Excel formula-injection protection
│   ├── db.py             # Parameterized MySQL connection handling
│   ├── deps.py           # JWT & RBAC dependency guards
│   ├── main.py           # FastAPI entry point
│   └── security.py       # Bcrypt password hashing & JWT utilities
├── sql/
│   └── schema_final.sql  # Complete MySQL 8.0 schema (tables, triggers, procedures, views, events)
├── sample_files/         # Fictional CSV datasets (clean & error test cases)
├── requirements.txt      # Python dependencies
├── .env.example          # Environment variable template
└── README.md             # Project documentation
```

---

## Setup & Quick Start

### 1. Database Setup (MySQL 8.0+)
```sql
-- 1. Execute sql/schema_final.sql in MySQL Workbench to create HR_PAYROLL_PROJECT
-- 2. Enable the MySQL Event Scheduler for automated audit cleanup:
SET GLOBAL event_scheduler = ON;
```

### 2. FastAPI Setup (Windows PowerShell)
```powershell
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
```
Generate a `JWT_SECRET` and configure `DB_USER`, `DB_PASSWORD`, and `DB_NAME` in `.env`:
```powershell
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

### 3. Run & Test via Swagger UI
```powershell
uvicorn app.main:app --reload
```
Open **http://127.0.0**, log in via `POST /api/v1/auth/login`, authorize with the JWT token, and test uploads using `sample_files/attendance_sample.csv` and `sample_files/employees_new_sample.csv`.

---

## Tech Stack
- **Database:** MySQL 8.0 (Tables, Constraints, Stored Procedures, Scalar Functions, Triggers, Views, Events)
- **Backend API:** Python, FastAPI, Uvicorn
- **Security:** JWT (`python-jose`), Bcrypt (`passlib`), Parameterized SQL Queries
- **Reporting:** Excel-safe CSV Exports, Power BI Desktop Ready Views

> **Note:** All sample files and user records in this repository contain fictional data created strictly for demonstration and portfolio purposes.
