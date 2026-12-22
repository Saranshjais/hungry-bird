"""Razorpay and SMTP credentials, edited in the admin panel and stored encrypted in app_settings.

Each integration is one encrypted row, so public settings never contain it (get_settings only returns
known keys). The key is derived from SECRET_KEY: rotating it means entering the credentials again.
Until an integration is saved in the panel, the server's environment variables are used.
"""
import base64
import hashlib
import hmac
import json
import re
from email.utils import parseaddr

from cryptography.fernet import Fernet, InvalidToken
from flask import current_app, has_request_context, request

from app import db
from app.models import AppSetting

SMTP_SECURITY_MODES = ("starttls", "ssl", "none")

# field -> config / environment variable name
FIELDS = {
    "razorpay": {
        "key_id": "RAZORPAY_KEY_ID",
        "key_secret": "RAZORPAY_KEY_SECRET",
        "webhook_secret": "RAZORPAY_WEBHOOK_SECRET",
    },
    "smtp": {
        "host": "SMTP_HOST",
        "port": "SMTP_PORT",
        "username": "SMTP_USERNAME",
        "password": "SMTP_PASSWORD",
        "from": "SMTP_FROM",
        "security": "SMTP_SECURITY",
    },
}
SECRET_FIELDS = {"razorpay": ("key_secret", "webhook_secret"), "smtp": ("password",)}

_HOST_RE = re.compile(r"^[A-Za-z0-9]([A-Za-z0-9.\-]{0,251}[A-Za-z0-9])?$")
_KEY_ID_RE = re.compile(r"^rzp_(test|live)_[A-Za-z0-9]{4,60}$")
_ADDRESS_RE = re.compile(r"^[^@\s<>]+@[^@\s<>]+\.[^@\s<>]+$")


def _row_key(name):
    return f"integration:{name}"


def _fernet():
    digest = hmac.new(current_app.config["SECRET_KEY"].encode("utf-8"),
                      b"streetzaika-integration-credentials-v1", hashlib.sha256).digest()
    return Fernet(base64.urlsafe_b64encode(digest))


def _load(name):
    """(source, values): source is "panel", "server" (environment) or "unreadable" (SECRET_KEY changed)."""
    holder = request._get_current_object() if has_request_context() else None
    cached = getattr(holder, "_hb_integrations", None) or {}
    if name in cached:
        return cached[name]

    fields = FIELDS[name]
    row = db.session.get(AppSetting, _row_key(name))
    if row is None or not row.value:
        result = "server", {f: current_app.config.get(var) or "" for f, var in fields.items()}
    else:
        try:
            stored = json.loads(_fernet().decrypt(row.value.encode("ascii")))
            result = "panel", {f: stored.get(f) or "" for f in fields}
        except (InvalidToken, ValueError):
            current_app.logger.error("Saved %s credentials can't be decrypted; was SECRET_KEY changed?", name)
            result = "unreadable", {f: "" for f in fields}
    if holder is not None:
        holder._hb_integrations = {**cached, name: result}
    return result


def _forget_cached():
    if has_request_context():
        request._get_current_object()._hb_integrations = None


def credentials(name):
    """The values in use, keyed by their config names (RAZORPAY_KEY_ID, SMTP_HOST, ...)."""
    _, values = _load(name)
    return {var: values[f] for f, var in FIELDS[name].items()}


def is_configured(name):
    _, values = _load(name)
    needed = ("key_id", "key_secret") if name == "razorpay" else ("host", "from")
    return all(values[f] for f in needed)


def describe(name):
    """What the panel may see. Secrets are reported only as saved / not saved."""
    source, values = _load(name)
    configured = is_configured(name)
    out = {
        "configured": configured,
        "source": source if configured or source != "server" else None,
        "secrets": {f: bool(values[f]) for f in SECRET_FIELDS[name]},
    }
    if name == "razorpay":
        key_id = values["key_id"]
        out["key_id_hint"] = f"{key_id[:9]}••••{key_id[-4:]}" if len(key_id) > 16 else ("••••" if key_id else "")
    else:
        out["fields"] = {f: values[f] for f in ("host", "username", "from")}
        out["fields"]["port"] = values["port"] or None
        out["fields"]["security"] = values["security"] or "starttls"
    return out


# -------------------- SAVING --------------------

def _text(data, field, label, max_len=255):
    value = data.get(field)
    if value is None:
        return ""
    if not isinstance(value, str):
        raise ValueError(f"{label} must be text")
    value = value.strip()
    if len(value) > max_len:
        raise ValueError(f"{label} is too long")
    if not value.isprintable():
        raise ValueError(f"{label} contains characters that aren't allowed")
    return value


def _secret(data, field, label):
    value = _text(data, field, label)
    if not value.isascii():
        raise ValueError(f"{label} contains characters that aren't allowed. Copy it again.")
    return value


def _clean_razorpay(data, current):
    key_id = _text(data, "key_id", "Key ID") or current["key_id"]
    key_secret = _secret(data, "key_secret", "Key secret")
    if not key_id:
        raise ValueError("Enter the Razorpay Key ID")
    if not _KEY_ID_RE.match(key_id):
        raise ValueError("The Key ID should start with rzp_test_ or rzp_live_")
    if not key_secret:
        if not current["key_secret"]:
            raise ValueError("Enter the Razorpay Key secret")
        if key_id != current["key_id"]:
            raise ValueError("Enter the Key secret that belongs to the new Key ID")
        key_secret = current["key_secret"]
    return {
        "key_id": key_id,
        "key_secret": key_secret,
        "webhook_secret": _secret(data, "webhook_secret", "Webhook secret") or current["webhook_secret"],
    }


def _clean_smtp(data, current):
    host = _text(data, "host", "Host")
    if not _HOST_RE.match(host):
        raise ValueError("Enter the mail server host, for example smtp.gmail.com")
    raw_port = data.get("port")
    try:
        port = int(raw_port) if raw_port not in (None, "") else 0
    except (TypeError, ValueError):
        raise ValueError("Port must be a number") from None
    if port and not 1 <= port <= 65535:
        raise ValueError("Port must be between 1 and 65535")
    if raw_port not in (None, "") and not port:
        raise ValueError("Port must be between 1 and 65535")
    security = _text(data, "security", "Security").lower() or "starttls"
    if security not in SMTP_SECURITY_MODES:
        raise ValueError("Security must be starttls, ssl or none")
    sender = _text(data, "from", "Sender")
    if not _ADDRESS_RE.match(parseaddr(sender)[1]):
        raise ValueError("Enter a sender email, for example Street Zaika <no-reply@yourdomain.com>")
    username = _secret(data, "username", "Username")
    password = _secret(data, "password", "Password")
    if not username:
        if password:
            raise ValueError("Enter the username that goes with the password")
    elif not password:
        # A saved password is only ever sent to the server and account it was entered for.
        same_target = (host, port, username, security) == (
            current["host"], int(current["port"] or 0), current["username"], current["security"] or "starttls")
        if current["password"] and not same_target:
            raise ValueError("Enter the password again when you change the host, port, username or security")
        if not current["password"]:
            raise ValueError("Enter the email password")
        password = current["password"]
    return {"host": host, "port": port, "username": username, "password": password,
            "from": sender, "security": security}


_CLEANERS = {"razorpay": _clean_razorpay, "smtp": _clean_smtp}


def save(name, data):
    """Validate and store; a blank secret keeps the saved one. Raises ValueError with a human message."""
    _, current = _load(name)
    values = _CLEANERS[name](data, current)
    row = db.session.get(AppSetting, _row_key(name))
    if row is None:
        row = AppSetting(key=_row_key(name))
        db.session.add(row)
    row.value = _fernet().encrypt(json.dumps(values).encode("utf-8")).decode("ascii")
    db.session.commit()
    _forget_cached()


def remove(name):
    """Forget the panel's credentials; environment variables (if any) apply again."""
    row = db.session.get(AppSetting, _row_key(name))
    if row is not None:
        db.session.delete(row)
        db.session.commit()
    _forget_cached()
