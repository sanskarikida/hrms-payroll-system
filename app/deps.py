"""Who is calling, and what may they do (roles: ADMIN, HR, MANAGER, EMPLOYEE)."""
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from .db import fetch_one
from .security import decode_token

bearer = HTTPBearer(auto_error=False, description="Paste the access_token you got from /auth/login")


def get_current_user(creds: HTTPAuthorizationCredentials | None = Depends(bearer)) -> dict:
    if creds is None:
        raise HTTPException(status_code=401, detail="Please log in first")
    data = decode_token(creds.credentials)
    user = fetch_one("SELECT user_id, emp_id, username, full_name, role, is_active FROM sec_system_users WHERE user_id = %s",
                     (data.get("uid"),))
    if not user or user["is_active"] != "Y":          # a switched-off user stops working at once
        raise HTTPException(status_code=401, detail="Please log in again")
    return user


def require_roles(*roles: str):
    """Use as:  user = Depends(require_roles("ADMIN", "HR"))"""
    def checker(user: dict = Depends(get_current_user)) -> dict:
        if user["role"] not in roles:
            raise HTTPException(status_code=403, detail="You do not have permission for this action")
        return user
    return checker


def scope_clause(user: dict, alias: str = "e") -> tuple[str, tuple]:
    """Which employees this user may see: ADMIN and HR everyone, MANAGER own team and self, EMPLOYEE only self."""
    if user["role"] in ("ADMIN", "HR"):
        return "1 = 1", ()
    if user["role"] == "MANAGER":
        return f"({alias}.reporting_manager_id = %s OR {alias}.emp_id = %s)", (user["emp_id"], user["emp_id"])
    return f"{alias}.emp_id = %s", (user["emp_id"],)
