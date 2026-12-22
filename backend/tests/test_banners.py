"""Home banners: image upload from the admin panel, public serving, clean-up."""
import io

from app import db
from app.models import AppImage

from conftest import admin_token, auth

PNG = b"\x89PNG\r\n\x1a\n" + b"0" * 64


def _upload(client, headers, data=PNG, name="b.png"):
    return client.post("/api/admin/banners/image", data={"image": (io.BytesIO(data), name)}, headers=headers)


def _count(app):
    with app.app_context():
        return db.session.query(AppImage).count()


def test_upload_publish_replace_delete(client, app):
    h = auth(admin_token(client, app, role="app_manager"))
    up = _upload(client, h)
    assert up.status_code == 201
    url = up.get_json()["image_url"]
    path = url[url.index("/api/"):]
    served = client.get(path)
    assert served.data == PNG and served.mimetype == "image/png"
    assert "immutable" in served.headers["Cache-Control"]

    made = client.post("/api/admin/banners", json={"title": "Art", "image_url": url, "show_title": False}, headers=h)
    assert made.status_code == 201
    banner = client.get("/api/app/config").get_json()["banners"][0]
    assert banner["image_url"] == url and banner["show_title"] is False

    # A second banner sharing the image keeps it alive when the first one changes picture.
    twin = client.post("/api/admin/banners", json={"title": "Twin", "image_url": url}, headers=h).get_json()["banner"]
    assert twin["show_title"] is True
    new_url = _upload(client, h).get_json()["image_url"]
    client.put(f"/api/admin/banners/{banner['id']}", json={"image_url": new_url}, headers=h)
    assert client.get(path).status_code == 200
    client.delete(f"/api/admin/banners/{twin['id']}", headers=h)
    assert client.get(path).status_code == 404
    client.delete(f"/api/admin/banners/{banner['id']}", headers=h)
    assert _count(app) == 0


def test_upload_rejects_bad_files_and_roles(client, app):
    h = auth(admin_token(client, app))
    assert _upload(client, h, b"<svg onload=alert(1)>", "x.png").status_code == 400
    assert _upload(client, h, b"").status_code == 400
    assert _upload(client, h, PNG + b"0" * (5 * 1024 * 1024)).status_code == 413
    assert _upload(client, {}).status_code == 401
    support = auth(admin_token(client, app, role="support"))
    assert _upload(client, support).status_code == 403
    assert _count(app) == 0
