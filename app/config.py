"""Settings come from the .env file, never from the code."""
import os

from dotenv import load_dotenv

load_dotenv()


def _flag(name: str, default: str) -> bool:
    return os.getenv(name, default).strip().lower() in ("1", "true", "yes", "y")


class Settings:
    db_host = os.getenv("DB_HOST", "localhost")
    db_port = int(os.getenv("DB_PORT", "port"))
    db_user = os.getenv("DB_USER", "user")
    db_password = os.getenv("DB_PASSWORD", "")
    db_name = os.getenv("DB_NAME", "HR_PAYROLL_PROJECT")
    jwt_secret = os.getenv("JWT_SECRET", "")
    jwt_minutes = int(os.getenv("JWT_EXPIRE_MINUTES", "60"))
    show_user_dropdown = _flag("SHOW_USER_DROPDOWN", "true")
    employee_upload_max_rows = int(os.getenv("EMPLOYEE_UPLOAD_MAX_ROWS", "500"))
    attendance_upload_max_rows = int(os.getenv("ATTENDANCE_UPLOAD_MAX_ROWS", "20000"))
    upload_max_mb = int(os.getenv("UPLOAD_MAX_MB", "10"))


settings = Settings()

if len(settings.jwt_secret) < 32:
    raise RuntimeError("Set JWT_SECRET in the .env file (32 or more characters). See .env.example.")
