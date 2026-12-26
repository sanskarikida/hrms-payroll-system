"""HRM API. Start it with:  uvicorn app.main:app --reload     then open  http://127.0.0"""
import logging

import pymysql
from fastapi import FastAPI, Request
from fastapi.openapi.docs import get_swagger_ui_html
from fastapi.openapi.utils import get_openapi
from fastapi.responses import HTMLResponse, JSONResponse

from .config import settings
from .db import fetch_all, friendly_db_error
from .routers import attendance, auth, employees, payroll

logging.basicConfig(level=logging.INFO)
log = logging.getLogger("hrm_api")

TAGS = [
    {"name": "1. Login", "description": "Pick your username, type your password, copy the token, click Authorize."},
    {"name": "2. Attendance", "description": "Upload the daily attendance CSV, and download the monthly attendance sheet."},
    {"name": "3. Upload new employees (CSV)", "description": "Add new people to the employee master."},
    {"name": "4. Payroll downloads", "description": "Payroll as CSV, by payroll month or by employee."},
]
app = FastAPI(
    title="HRM API",
    version="1.0.0",
    openapi_tags=TAGS,
    docs_url=None,
    description="Five jobs: upload daily attendance, upload new employees, download payroll by month, "
                "download the monthly attendance sheet, download payroll by employee. "
                "Every change is recorded in sec_audit_log."
)


@app.exception_handler(pymysql.MySQLError)
async def database_error_handler(request: Request, exc: pymysql.MySQLError):
    """One place that turns database errors into clear, safe messages."""
    status_code, message = friendly_db_error(exc)
    if status_code == 500:
        log.error("Database error on %s %s: %s", request.method, request.url.path, exc)
    return JSONResponse(status_code=status_code, content={"detail": message})


for module in (auth, attendance, employees, payroll):
    app.include_router(module.router)


def custom_openapi():
    """Builds the Swagger description. The login form's username box becomes a DROPDOWN of the active users."""
    schema = get_openapi(title=app.title, version=app.version, description=app.description,
                         routes=app.routes, tags=app.openapi_tags)
    if settings.show_user_dropdown:
        try:
            names = [r["username"] for r in fetch_all(
                "SELECT username FROM sec_system_users WHERE is_active = 'Y' ORDER BY username")]
            content = schema["paths"]["/api/v1/auth/login"]["post"]["requestBody"]["content"]
            form = next(iter(content.values()))["schema"]
            ref = form.get("$ref")
            target = schema["components"]["schemas"][ref.split("/")[-1]] if ref else form
            target["properties"]["username"]["enum"] = names
            target["properties"]["username"]["description"] = "Pick your username from the list"
        except Exception as exc:
            log.warning("Could not build the username dropdown: %s", exc)
    return schema


app.openapi = custom_openapi


@app.get("/docs", include_in_schema=False)
async def custom_swagger_ui_html():
    """Serves a compact Swagger UI keeping Server Response & Download buttons visible."""
    html = get_swagger_ui_html(
        openapi_url=app.openapi_url,
        title=f"{app.title} - Swagger UI",
        swagger_ui_parameters={
            "persistAuthorization": True,
            "defaultModelsExpandDepth": -1,
            "defaultModelExpandDepth": -1,
            "tryItOutEnabled": True,
        },
    ).body.decode("utf-8")

    # Only hide Curl, Request URL, Response Headers, and static Example/Schema documentation
    compact_css = """
    <style>
        .curl-command,
        .request-url,
        .response-headers,
        .responses-table:not(.live-responses-table),
        .responses-inner > div > div > h4:nth-of-type(1),
        .responses-inner > div > div > h4:nth-of-type(2) {
            display: none !important;
        }
        /* Hide 'Response headers' label while keeping 'Response body' and Download button */
        .live-responses-table .response-col_description > div > h5:nth-of-type(2) {
            display: none !important;
        }
    </style>
    """

    user_badge_and_logout_js = """
    <script>
    // 1. Intercept the Authorize modal's 'Logout' button to call /api/v1/auth/logout automatically
    document.addEventListener('click', function(e) {
        const btn = e.target.closest('button');
        if (btn && btn.innerText.trim() === 'Logout' && btn.closest('.modal-ux-content')) {
            const authData = localStorage.getItem('authorized');
            if (authData) {
                try {
                    const token = JSON.parse(authData)?.HTTPBearer?.value;
                    if (token) {
                        fetch('/api/v1/auth/logout', {
                            method: 'POST',
                            headers: { 'Authorization': 'Bearer ' + token }
                        }).catch(err => console.error('Audit logout failed:', err));
                    }
                } catch (err) {}
            }
        }
    }, true);

    // 2. Display logged-in user badge next to Authorize button and inside modal
    setInterval(() => {
        const authData = localStorage.getItem('authorized');
        let displayLabel = '';

        if (authData) {
            try {
                const parsed = JSON.parse(authData);
                const token = parsed?.HTTPBearer?.value;
                if (token) {
                    const base64Url = token.split('.')[1];
                    const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/');
                    const payload = JSON.parse(atob(base64));
                    const name = payload.username || payload.name || payload.sub || '';
                    const role = payload.role ? ` (${payload.role})` : '';
                    if (name) displayLabel = name + role;
                }
            } catch (e) {
                displayLabel = '';
            }
        }

        const authWrapper = document.querySelector('.auth-wrapper');
        if (authWrapper) {
            let topBadge = document.getElementById('logged-in-user-badge');
            if (!topBadge) {
                topBadge = document.createElement('span');
                topBadge.id = 'logged-in-user-badge';
                topBadge.style.cssText = 'margin-right: 12px; font-weight: bold; color: #2e7d32; font-family: sans-serif;';
                authWrapper.prepend(topBadge);
            }
            topBadge.innerText = displayLabel ? 'Logged in as: ' + displayLabel : '';
        }

        const modalAuthText = document.querySelector('.modal-ux-content h6');
        if (modalAuthText) {
            let modalBadge = document.getElementById('modal-user-badge');
            if (!modalBadge) {
                modalBadge = document.createElement('p');
                modalBadge.id = 'modal-user-badge';
                modalBadge.style.cssText = 'font-weight: bold; color: #2e7d32; margin-top: 6px;';
                modalAuthText.insertAdjacentElement('afterend', modalBadge);
            }
            modalBadge.innerText = displayLabel ? 'User: ' + displayLabel : '';
        }
    }, 500);
    </script>
    """
    html = html.replace("</head>", compact_css + "</head>")
    html = html.replace("</body>", user_badge_and_logout_js + "</body>")
    return HTMLResponse(html)
