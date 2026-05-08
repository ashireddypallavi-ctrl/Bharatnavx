import hmac
import secrets

from flask import abort, request, session


CSRF_SESSION_KEY = "_csrf_token"
CSRF_HEADER_NAME = "X-CSRF-Token"
SAFE_METHODS = {"GET", "HEAD", "OPTIONS", "TRACE"}


def generate_csrf_token() -> str:
    token = session.get(CSRF_SESSION_KEY)
    if not token:
        token = secrets.token_urlsafe(32)
        session[CSRF_SESSION_KEY] = token
    return token


def validate_csrf_request(exempt_prefixes=()) -> None:
    if request.method in SAFE_METHODS:
        return

    request_path = request.path or ""
    if exempt_prefixes and any(request_path.startswith(prefix) for prefix in exempt_prefixes):
        return

    expected_token = session.get(CSRF_SESSION_KEY)
    provided_token = request.form.get("csrf_token") or request.headers.get(CSRF_HEADER_NAME)

    if not expected_token or not provided_token or not hmac.compare_digest(expected_token, provided_token):
        abort(400, description="Invalid or missing CSRF token.")