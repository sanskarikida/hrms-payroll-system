"""Writes a line into sec_audit_log for changes that the database triggers cannot see on their own."""
import json


def write_audit(cur, table_name: str, record_id, action: str, old_value, new_value, username: str) -> None:
    """Call this with the SAME cursor as the change, so the change and its audit line are saved together."""
    cur.execute(
        "INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by) "
        "VALUES (%s, %s, %s, %s, %s, %s)",
        (table_name, None if record_id is None else str(record_id), action,
         None if old_value is None else json.dumps(old_value, default=str),
         None if new_value is None else json.dumps(new_value, default=str), username))
