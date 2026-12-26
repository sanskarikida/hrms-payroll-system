"""Password checking (bcrypt) and login tokens (JWT)."""
from datetime import datetime, timedelta, timezone

import bcrypt
import jwt
from fastapi import HTTPException

from .config import settings

ALGORITHM = "HS256"


def verify_password(password: str, password_hash: str) -> bool:
    """Checks a typed password against the bcrypt hash stored in sec_system_users.password_hash."""
    try:
        stored = password_hash.strip()
        if stored.startswith("$2y$"):          # the same hash written by PHP tools; Python calls it $2b$
            stored = "$2b$" + stored[4:]
        return bcrypt.checkpw(password.encode()[:72], stored.encode())
    except (ValueError, AttributeError):       # not a valid bcrypt hash (for example a placeholder)
        return False


def create_token(user: dict) -> str:
    payload = {"uid": user["user_id"], "sub": user["username"],
               "exp": datetime.now(timezone.utc) + timedelta(minutes=settings.jwt_minutes)}
    return jwt.encode(payload, settings.jwt_secret, algorithm=ALGORITHM)


def decode_token(token: str) -> dict:
    try:
        return jwt.decode(token, settings.jwt_secret, algorithms=[ALGORITHM])
    except jwt.PyJWTError:
        raise HTTPException(status_code=401, detail="Please log in again")
