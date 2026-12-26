"""Login & Logout. The username list on the login form is a dropdown (filled from sec_system_users by main.py).
Five wrong passwords lock the account for 15 minutes. Every login success, failure, lock, and logout is written to sec_audit_log."""
from fastapi import APIRouter, Depends, Form, HTTPException

from ..audit import write_audit
from ..config import settings
from ..db import connection, fetch_one
from ..deps import get_current_user
from ..security import create_token, verify_password

router = APIRouter(prefix="/api/v1/auth", tags=["1. Login"])

MAX_FAILED = 5
LOCK_MINUTES = 15


@router.post("/login", summary="Log in: pick your username, type your password, copy the access_token")
def login(username: str = Form(..., description="Your username"),
          password: str = Form(..., json_schema_extra={"format": "password"}, description="Your password")):
    """After you Execute, copy the `access_token` value, click the green **Authorize** button at the top of this page
    and paste it there. Then all the other endpoints work."""
    user = fetch_one(
        "SELECT user_id, username, role, emp_id, password_hash, is_active, failed_attempts, "
        "(locked_until IS NOT NULL AND locked_until > NOW()) AS is_locked "
        "FROM sec_system_users WHERE username = %s", (username,))
    wrong = HTTPException(status_code=401, detail="Wrong username or password")
    if not user or user["is_active"] != "Y":
        raise wrong
    if user["is_locked"]:
        raise HTTPException(status_code=423, detail="Too many wrong passwords. Try again in a few minutes.")

    if not verify_password(password, user["password_hash"]):
        with connection(user["username"], autocommit=False) as conn, conn.cursor() as cur:
            cur.execute("UPDATE sec_system_users SET "
                        "locked_until = IF(failed_attempts + 1 >= %s, DATE_ADD(NOW(), INTERVAL %s MINUTE), locked_until), "
                        "failed_attempts = failed_attempts + 1 WHERE user_id = %s", (MAX_FAILED, LOCK_MINUTES, user["user_id"]))
            cur.execute("SELECT failed_attempts, locked_until FROM sec_system_users WHERE user_id = %s", (user["user_id"],))
            now = cur.fetchone()
            write_audit(cur, "authenticate", user["user_id"], "LOGIN_FAILED", {"failed_attempts": user["failed_attempts"]},
                        {"event": "WRONG PASSWORD", "failed_attempts": now["failed_attempts"],
                         "locked_until": now["locked_until"]}, user["username"])
            conn.commit()
        raise wrong

    with connection(user["username"], autocommit=False) as conn, conn.cursor() as cur:
        cur.execute("UPDATE sec_system_users SET failed_attempts = 0, locked_until = NULL, last_login_at = NOW() "
                    "WHERE user_id = %s", (user["user_id"],))
        write_audit(cur, "authenticate", user["user_id"], "LOGIN", {"failed_attempts": user["failed_attempts"]},
                    {"event": "LOGIN", "failed_attempts": 0}, user["username"])
        conn.commit()
    return {"access_token": create_token(user), "token_type": "bearer", "role": user["role"],
            "expires_in_minutes": settings.jwt_minutes}


@router.post("/logout",include_in_schema=False, summary="Log out and record the logout event in the audit log")
def logout(user: dict = Depends(get_current_user)):
    """Records a LOGOUT event in sec_audit_log for the currently authenticated user."""
    with connection(user["username"], autocommit=False) as conn, conn.cursor() as cur:
        write_audit(cur, "authenticate", user["user_id"], "LOGOUT", None,
                    {"event": "LOGOUT"}, user["username"])
        conn.commit()
    return {"message": "Logged out miss you"}
