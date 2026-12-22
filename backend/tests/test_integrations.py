"""Razorpay / SMTP credentials managed from the admin panel."""
import smtplib

import pytest

import app.emailer as hb_emailer
import app.payments as hb_payments
from app import db
from app.models import AppSetting
from conftest import admin_token, auth, build_app

RAZORPAY = {"key_id": "rzp_test_ABCDEF123456", "key_secret": "super-secret-key", "webhook_secret": "hook-secret"}
SMTP = {"host": "smtp.mail.test", "port": 587, "username": "mailer", "password": "mail-pass",
        "from": "Street Zaika <hi@mail.test>", "security": "starttls"}
SECRETS = ("super-secret-key", "hook-secret", "mail-pass")


@pytest.fixture
def boss(client, app):
    return auth(admin_token(client, app))


def put(client, headers, name, body):
    return client.put(f"/api/admin/integrations/{name}", json=body, headers=headers)


def creds(app, name):
    with app.app_context():
        return hb_payments.integrations.credentials(name)


@pytest.mark.parametrize("role", ["moderator", "support", "city_manager", "app_manager"])
def test_only_super_admin(client, app, role):
    headers = auth(admin_token(client, app, role=role))
    base = "/api/admin/integrations"
    assert client.get(base, headers=headers).status_code == 403
    assert put(client, headers, "razorpay", RAZORPAY).status_code == 403
    assert client.delete(f"{base}/razorpay", headers=headers).status_code == 403
    assert client.post(f"{base}/smtp/test", headers=headers).status_code == 403
    assert client.get(base).status_code == 401


def test_secrets_are_encrypted_and_never_returned(client, app, boss):
    bodies = [put(client, boss, "razorpay", RAZORPAY), put(client, boss, "smtp", SMTP)]
    assert [r.status_code for r in bodies] == [200, 200]
    bodies += [client.get(p, headers=boss) for p in
               ("/api/admin/integrations", "/api/admin/app-settings", "/api/app/config")]
    with app.app_context():
        stored = " ".join(r.value for r in AppSetting.query.all())
    for secret in SECRETS + (RAZORPAY["key_id"],):
        assert secret not in stored
        assert all(secret not in r.get_data(as_text=True) for r in bodies)
    assert "integration:" not in bodies[-1].get_data(as_text=True)
    item = bodies[2].get_json()["integrations"]["razorpay"]
    assert item == {"configured": True, "source": "panel", "key_id_hint": "rzp_test_••••3456",
                    "secrets": {"key_secret": True, "webhook_secret": True}}


def test_saved_keys_apply_immediately_and_removal_restores_server_values(client, app, boss):
    assert client.get("/api/app/config").get_json()["premium"]["payments_available"] is False
    resp = put(client, boss, "razorpay", RAZORPAY)
    assert resp.get_json()["services"]["payments_available"] is True
    assert client.get("/api/app/config").get_json()["premium"]["payments_available"] is True
    resp = client.delete("/api/admin/integrations/razorpay", headers=boss)
    assert resp.get_json()["services"]["payments_available"] is False
    assert resp.get_json()["integrations"]["razorpay"]["source"] is None

    put(client, boss, "smtp", SMTP)
    assert creds(app, "smtp")["SMTP_HOST"] == "smtp.mail.test"
    resp = client.delete("/api/admin/integrations/smtp", headers=boss)
    assert resp.get_json()["integrations"]["smtp"]["source"] == "server"
    assert creds(app, "smtp")["SMTP_HOST"] == "smtp.example.test"


def test_blank_secret_keeps_saved_one(client, app, boss):
    put(client, boss, "razorpay", RAZORPAY)
    assert put(client, boss, "razorpay", {"webhook_secret": "new-hook"}).status_code == 200
    saved = creds(app, "razorpay")
    assert saved["RAZORPAY_KEY_SECRET"] == "super-secret-key" and saved["RAZORPAY_WEBHOOK_SECRET"] == "new-hook"

    put(client, boss, "smtp", SMTP)
    assert put(client, boss, "smtp", {**SMTP, "password": "", "from": "new@mail.test"}).status_code == 200
    assert creds(app, "smtp")["SMTP_PASSWORD"] == "mail-pass"


@pytest.mark.parametrize("change", [{"host": "evil.test"}, {"port": 25}, {"username": "x"}, {"security": "none"}])
def test_saved_password_is_not_reused_for_another_server(client, app, boss, change):
    put(client, boss, "smtp", SMTP)
    resp = put(client, boss, "smtp", {**SMTP, "password": "", **change})
    assert resp.status_code == 400 and "password again" in resp.get_json()["error"]
    assert creds(app, "smtp")["SMTP_HOST"] == "smtp.mail.test"


@pytest.mark.parametrize("name,body", [
    ("razorpay", {}), ("razorpay", {**RAZORPAY, "key_id": "nope"}), ("razorpay", {**RAZORPAY, "key_secret": ""}),
    ("razorpay", {**RAZORPAY, "key_secret": 5}), ("razorpay", {**RAZORPAY, "key_secret": "pä"}), ("razorpay", []),
    ("smtp", {**SMTP, "host": "bad host"}), ("smtp", {**SMTP, "port": "abc"}), ("smtp", {**SMTP, "port": 70000}),
    ("smtp", {**SMTP, "from": "nobody"}), ("smtp", {**SMTP, "from": "a@b.test\nBcc: x@y.test"}),
    ("smtp", {**SMTP, "security": "tls9"}), ("smtp", {**SMTP, "password": ""}), ("smtp", {**SMTP, "username": ""}),
])
def test_bad_input_is_rejected(client, app, boss, name, body):
    assert put(client, boss, name, body).status_code == 400
    with app.app_context():
        assert AppSetting.query.count() == 0


def test_new_key_id_needs_its_secret(client, boss):
    put(client, boss, "razorpay", RAZORPAY)
    assert put(client, boss, "razorpay", {"key_id": "rzp_test_ZZZZZZ999999"}).status_code == 400


def test_changed_secret_key_reports_unreadable_and_can_be_re_entered(client, app, boss, tmp_path):
    put(client, boss, "razorpay", RAZORPAY)
    other = build_app(tmp_path, SECRET_KEY="another-secret-key-for-the-rotation-test",
                      SQLALCHEMY_DATABASE_URI=app.config["SQLALCHEMY_DATABASE_URI"])
    c2 = other.test_client()
    headers = auth(admin_token(c2, other, username="second"))
    item = c2.get("/api/admin/integrations", headers=headers).get_json()["integrations"]["razorpay"]
    assert item["source"] == "unreadable" and item["configured"] is False
    assert c2.get("/api/app/config").status_code == 200
    assert put(c2, headers, "razorpay", RAZORPAY).get_json()["integrations"]["razorpay"]["source"] == "panel"


def test_webhook_uses_panel_secret(client, boss):
    url, body = "/api/payments/webhook", b'{"event":"other"}'
    assert client.post(url, data=body).status_code == 503
    put(client, boss, "razorpay", RAZORPAY)
    sig = hb_payments._hmac_hex("hook-secret", body)
    assert client.post(url, data=body, headers={"X-Razorpay-Signature": sig}).status_code == 200
    assert client.post(url, data=body, headers={"X-Razorpay-Signature": "bad"}).status_code == 400


@pytest.mark.parametrize("status,expected", [(200, 200), (401, 502), (500, 502)])
def test_razorpay_test_button(client, boss, monkeypatch, status, expected):
    url = "/api/admin/integrations/razorpay/test"
    assert client.post(url, headers=boss).status_code == 409
    put(client, boss, "razorpay", RAZORPAY)
    seen = []

    def fake_get(address, auth=None, timeout=None):
        seen.append(auth)
        return type("R", (), {"status_code": status})()

    monkeypatch.setattr(hb_payments.requests, "get", fake_get)
    assert client.post(url, headers=boss).status_code == expected
    assert seen == [(RAZORPAY["key_id"], RAZORPAY["key_secret"])]


def test_smtp_test_button(client, boss, monkeypatch):
    calls = {}

    class FakeSMTP:
        def __init__(self, host, port, timeout=None):
            calls["server"] = (host, port)

        def __enter__(self):
            return self

        def __exit__(self, *exc):
            return False

        def starttls(self, context=None):
            calls["tls"] = True

        def login(self, username, password):
            if calls.get("reject"):
                raise smtplib.SMTPAuthenticationError(535, b"no")
            calls["login"] = (username, password)

        def send_message(self, msg):
            calls["to"] = msg["To"]

    monkeypatch.setattr(hb_emailer.smtplib, "SMTP", FakeSMTP)
    put(client, boss, "smtp", SMTP)
    url = "/api/admin/integrations/smtp/test"
    assert client.post(url, headers=boss).status_code == 200
    assert calls == {"server": ("smtp.mail.test", 587), "tls": True, "login": ("mailer", "mail-pass"),
                     "to": "super_admin@staff.test"}
    calls["reject"] = True
    resp = client.post(url, headers=boss)
    assert resp.status_code == 502 and "username or password" in resp.get_json()["error"]
