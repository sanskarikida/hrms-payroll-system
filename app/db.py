"""All database access goes through this file.

  * Every value is passed as a parameter (%s), never pasted into the SQL text. This stops SQL injection.
  * Every connection tells MySQL who the user is (@current_user_id), so the audit triggers write the
    real person's username into sec_audit_log.
"""
from contextlib import contextmanager

import pymysql
import pymysql.cursors

from .config import settings


def _connect(autocommit: bool):
    return pymysql.connect(
        host=settings.db_host, port=settings.db_port, user=settings.db_user, password=settings.db_password,
        database=settings.db_name, charset="utf8mb4", cursorclass=pymysql.cursors.DictCursor, autocommit=autocommit)


@contextmanager
def connection(app_user: str | None = None, autocommit: bool = True):
    conn = _connect(autocommit)
    try:
        if app_user:
            with conn.cursor() as cur:
                cur.execute("SET @current_user_id = %s", (app_user,))
        yield conn
    finally:
        conn.close()


def fetch_all(sql: str, params: tuple = ()) -> list[dict]:
    with connection() as conn, conn.cursor() as cur:
        cur.execute(sql, params)
        return list(cur.fetchall())


def fetch_one(sql: str, params: tuple = ()) -> dict | None:
    rows = fetch_all(sql, params)
    return rows[0] if rows else None


def friendly_db_error(exc: pymysql.MySQLError) -> tuple[int, str]:
    """Turns a MySQL error into (HTTP status, a safe message). Internal details are never sent out."""
    code = exc.args[0] if exc.args else 0
    message = exc.args[1] if len(exc.args) > 1 else ""
    if code == 1644:                       # our own messages written inside the procedures and triggers
        return 400, message
    if code == 1062:
        return 409, "That record already exists (duplicate value)"
    if code in (1451, 1452):
        return 400, "A related record was not found, or the record is still in use"
    if code in (3819, 4025):
        return 400, "A value breaks a data rule (check dates, amounts and codes)"
    if code in (1265, 1292, 1366):
        return 400, "A value has the wrong format"
    if code == 1048:
        return 400, "A required value is missing"
    if code == 1406:
        return 400, "A value is too long"
    return 500, "Database error"
