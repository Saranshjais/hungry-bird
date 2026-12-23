"""Vendor photos: stock pictures are hidden, admins can upload real ones."""
import io

from app import db
from app.models import AppImage, Vendor

from conftest import admin_token, auth, make_city, make_vendor

STOCK = "https://images.unsplash.com/photo-1546833999-b9f581a1996d?q=80&w=600"
PNG = b"\x89PNG\r\n\x1a\n" + b"0" * 64


def _upload(client, headers, data=PNG):
    return client.post("/api/admin/vendors/image", data={"image": (io.BytesIO(data), "v.png")}, headers=headers)


def _images(app):
    with app.app_context():
        return db.session.query(AppImage).count()


def _vendor(app, **kw):
    city = make_city(app)
    return make_vendor(app, city, "Photo Stall", **kw)


def test_stock_photo_is_hidden_but_real_photo_is_shown(client, app):
    vid = _vendor(app, image_url=STOCK)
    h = auth(admin_token(client, app))
    assert "unsplash" not in client.get(f"/api/vendors/{vid}").get_data(as_text=True)
    assert "unsplash" not in client.get("/api/vendors").get_data(as_text=True)
    assert client.get(f"/api/admin/vendors/{vid}", headers=h).get_json()["vendor"]["image_url"] is None

    real = "https://example.com/unsplash.jpg"
    client.put(f"/api/admin/vendors/{vid}", json={"image_url": real}, headers=h)
    assert real in client.get("/api/vendors").get_data(as_text=True)


def test_upload_replace_and_delete_cleans_up(client, app):
    vid = _vendor(app, image_url=STOCK)
    h = auth(admin_token(client, app, role="moderator"))
    first = _upload(client, h).get_json()["image_url"]
    assert client.put(f"/api/admin/vendors/{vid}", json={"image_url": first}, headers=h).status_code == 200
    assert client.get(first[first.index("/api/"):]).data == PNG
    client.put(f"/api/admin/vendors/{vid}", json={"name": "Renamed"}, headers=h)
    assert _images(app) == 1
    second = _upload(client, h).get_json()["image_url"]
    client.put(f"/api/admin/vendors/{vid}", json={"image_url": second}, headers=h)
    assert _images(app) == 1
    client.delete(f"/api/admin/vendors/{vid}", headers=h)
    assert _images(app) == 0


def test_banner_change_keeps_an_image_a_vendor_uses(client, app):
    vid = _vendor(app)
    h = auth(admin_token(client, app))
    url = _upload(client, h).get_json()["image_url"]
    client.put(f"/api/admin/vendors/{vid}", json={"image_url": url}, headers=h)
    banner = client.post("/api/admin/banners", json={"title": "B", "image_url": url}, headers=h).get_json()["banner"]
    client.delete(f"/api/admin/banners/{banner['id']}", headers=h)
    assert _images(app) == 1


def test_missing_photo_filter(client, app):
    city = make_city(app)
    make_vendor(app, city, "Stock", image_url=STOCK)
    make_vendor(app, city, "Empty")
    make_vendor(app, city, "Real", image_url="https://example.com/a.jpg")
    h = auth(admin_token(client, app))
    found = client.get("/api/admin/vendors?flag=missing_photo", headers=h).get_json()["vendors"]
    assert {v["name"] for v in found} == {"Stock", "Empty"}


def test_upload_permissions_and_bad_files(client, app):
    assert _upload(client, {}).status_code == 401
    assert _upload(client, auth(admin_token(client, app, role="support"))).status_code == 403
    h = auth(admin_token(client, app))
    assert _upload(client, h, b"<svg onload=alert(1)>").status_code == 400
    assert _images(app) == 0
