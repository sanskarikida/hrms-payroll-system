"""Reading uploaded CSV files and building CSV downloads."""
import csv
import datetime as dt
import io
from decimal import Decimal, InvalidOperation

from fastapi import HTTPException, UploadFile
from fastapi.responses import Response


def parse_csv_bytes(raw: bytes, filename: str, required: list[str], max_rows: int, max_mb: int):
    """Returns the list of (row_number, {column: text}). Row number 2 is the first data row (row 1 is the header)."""
    if not (filename or "").lower().endswith(".csv"):
        raise HTTPException(400, "Upload a .csv file")
    if not raw:
        raise HTTPException(400, "The file is empty")
    if len(raw) > max_mb * 1024 * 1024:
        raise HTTPException(413, f"The file is larger than {max_mb} MB")
    try:
        text = raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        raise HTTPException(400, "Save the file as CSV UTF-8 and upload it again")
    reader = csv.DictReader(io.StringIO(text))
    if not reader.fieldnames:
        raise HTTPException(400, "The file has no header row")
    headers = [(h or "").strip().lower() for h in reader.fieldnames]
    if len(set(headers)) != len(headers):
        raise HTTPException(400, "The header row has the same column name twice")
    missing = [c for c in required if c not in headers]
    if missing:
        hint = " (the columns must be separated by commas)" if len(headers) == 1 and ";" in headers[0] else ""
        raise HTTPException(400, f"Missing column(s): {', '.join(missing)}{hint}")
    reader.fieldnames = headers
    rows = []
    try:
        for number, record in enumerate(reader, start=2):
            clean = {k: (v or "").strip() for k, v in record.items() if k is not None and isinstance(v, (str, type(None)))}
            if not any(clean.values()):
                continue                                   # skip empty lines
            rows.append((number, clean))
            if len(rows) > max_rows:
                raise HTTPException(400, f"The file has more than {max_rows} rows. Split it into smaller files.")
    except csv.Error:
        raise HTTPException(400, "The file could not be read as CSV")
    if not rows:
        raise HTTPException(400, "The file has a header but no data rows")
    return rows


async def read_csv_upload(file: UploadFile, required: list[str], max_rows: int, max_mb: int):
    raw = await file.read()
    return raw, parse_csv_bytes(raw, file.filename or "", required, max_rows, max_mb)


# ---------- converting text from the file ----------
def parse_date(value: str) -> dt.date | None:
    """Accepts 2026-11-02, 02-11-2026, 02/11/2026. Empty gives None."""
    if not value:
        return None
    text = value.strip()[:10]
    for fmt in ("%Y-%m-%d", "%d-%m-%Y", "%d/%m/%Y"):
        try:
            return dt.datetime.strptime(text, fmt).date()
        except ValueError:
            continue
    raise ValueError(f"'{value}' is not a valid date (use YYYY-MM-DD)")


def parse_time(value: str, day: dt.date) -> dt.datetime | None:
    """Accepts 09:05, 09:05:30 or a full date and time. Empty gives None."""
    if not value:
        return None
    text = value.strip()
    for fmt in ("%H:%M", "%H:%M:%S"):
        try:
            return dt.datetime.combine(day, dt.datetime.strptime(text, fmt).time())
        except ValueError:
            continue
    for fmt in ("%Y-%m-%d %H:%M", "%Y-%m-%d %H:%M:%S", "%d-%m-%Y %H:%M"):
        try:
            return dt.datetime.strptime(text, fmt)
        except ValueError:
            continue
    raise ValueError(f"'{value}' is not a valid time (use HH:MM)")


def parse_int(value: str, default: int = 0) -> int:
    if not value:
        return default
    try:
        number = int(float(value))
    except ValueError:
        raise ValueError(f"'{value}' is not a whole number")
    if number < 0:
        raise ValueError("The number cannot be negative")
    return number


def parse_decimal(value: str, default: Decimal = Decimal("0")) -> Decimal:
    if not value:
        return default
    try:
        number = Decimal(value)
    except InvalidOperation:
        raise ValueError(f"'{value}' is not a valid amount")
    if number < 0:
        raise ValueError("The amount cannot be negative")
    return number


# ---------- building a CSV download ----------
def _cell(value):
    if value is None:
        return ""
    if isinstance(value, dt.datetime):
        return value.strftime("%Y-%m-%d %H:%M:%S")
    if isinstance(value, dt.date):
        return value.isoformat()
    if isinstance(value, Decimal):
        return format(value, "f")
    if isinstance(value, str) and value[:1] in ("=", "+", "-", "@", "\t", "\r"):
        return "'" + value                                  # stops Excel running a typed formula
    return value


def csv_response(filename: str, columns: list[str], rows: list[dict]) -> Response:
    out = io.StringIO()
    writer = csv.writer(out)
    writer.writerow(columns)
    for row in rows:
        writer.writerow([_cell(row.get(c)) for c in columns])
    return Response("\ufeff" + out.getvalue(),             # the BOM makes Excel read UTF-8 correctly
                    media_type="text/csv; charset=utf-8",
                    headers={"Content-Disposition": f'attachment; filename="{filename}"'})
