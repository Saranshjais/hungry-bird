"""Category photos: admins can upload them, and unused uploads are cleaned up."""
import io

from app import db
from app.models import AppImage

from conftest import admin_token, auth

PNG = b"\x89PNG\r\n\x1a\n" + b"0" * 64


def _upload(client, headers, data=PNG):
    return client.post("/api/admin/categories/image", data={"image": (io.BytesIO(data), "c.png")}, headers=headers)


def _images(app):
    with app.app_context():
        return db.session.query(AppImage).count()


def test_upload_replace_and_delete(client, app):
    h = auth(admin_token(client, app, role="moderator"))
    first = _upload(client, h).get_json()["image_url"]
    cat = client.post("/api/admin/categories", json={"name": "Momos", "image_url": first}, headers=h).get_json()["category"]
    assert cat["image_url"] == first
    assert first in client.get("/api/categories").get_data(as_text=True)
    url = f"/api/admin/categories/{cat['id']}"
    client.put(url, json={"sort_order": 3}, headers=h)
    assert _images(app) == 1
    second = _upload(client, h).get_json()["image_url"]
    client.put(url, json={"image_url": second}, headers=h)
    assert _images(app) == 1
    assert client.get(second[second.index("/api/"):]).data == PNG
    client.delete(url, headers=h)
    assert _images(app) == 0


def test_banner_delete_keeps_an_image_a_category_uses(client, app):
    h = auth(admin_token(client, app))
    image = _upload(client, h).get_json()["image_url"]
    client.post("/api/admin/categories", json={"name": "Momos", "image_url": image}, headers=h)
    banner = client.post("/api/admin/banners", json={"title": "B", "image_url": image}, headers=h).get_json()["banner"]
    client.delete(f"/api/admin/banners/{banner['id']}", headers=h)
    assert _images(app) == 1


def test_upload_permissions_and_bad_files(client, app):
    assert _upload(client, {}).status_code == 401
    assert _upload(client, auth(admin_token(client, app, role="support"))).status_code == 403
    assert _upload(client, auth(admin_token(client, app)), b"<svg onload=alert(1)>").status_code == 400
    assert _images(app) == 0
