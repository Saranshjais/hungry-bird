"""Google Maps link and YouTube video on vendors."""
from urllib.parse import parse_qs, urlparse

import pytest

from app.models import youtube_id

from conftest import admin_token, auth, make_city, make_vendor, set_settings


@pytest.mark.parametrize("url,expected", [
    ("https://www.youtube.com/watch?v=5X4v_jy4h-E", "5X4v_jy4h-E"),
    ("https://m.youtube.com/watch?app=desktop&v=5X4v_jy4h-E&t=3", "5X4v_jy4h-E"),
    ("https://youtu.be/5X4v_jy4h-E?si=x", "5X4v_jy4h-E"),
    ("https://youtube.com/shorts/5X4v_jy4h-E", "5X4v_jy4h-E"),
    ("https://evil.test/?u=https://youtu.be/5X4v_jy4h-E", None),
    ("javascript:alert(1)//youtu.be/5X4v_jy4h-E", None),
    ("https://youtu.be/5X4v_jy4h-E99", None),
    ("https://www.youtube.com/@channel", None),
    (None, None),
])
def test_youtube_id(url, expected):
    assert youtube_id(url) == expected


def _maps_query(client, vid):
    vendor = client.get(f"/api/vendors/{vid}").get_json()
    vendor = vendor.get("vendor", vendor)
    url = urlparse(vendor["google_maps_url"])
    assert (url.scheme, url.netloc, url.path) == ("https", "www.google.com", "/maps/search/")
    return {k: v[0] for k, v in parse_qs(url.query).items()}


def test_google_maps_link(client, app):
    city = make_city(app)
    exact = make_vendor(app, city, "A & B Chaat", address_text="MI Road, Jaipur", place_id="ChIJabc")
    plain = make_vendor(app, city, "Sahu Chai", area="Chaura Rasta", place_id="osm-1")
    bare = make_vendor(app, city, "Bare")
    assert _maps_query(client, exact) == {"api": "1", "query": "A & B Chaat, MI Road, Jaipur", "query_place_id": "ChIJabc"}
    assert _maps_query(client, plain) == {"api": "1", "query": "Sahu Chai, Chaura Rasta, Jaipur"}
    assert _maps_query(client, bare)["query"] == "Bare, Jaipur"


def test_admin_sets_and_clears_video(client, app):
    vid = make_vendor(app, make_city(app), "Stall")
    h = auth(admin_token(client, app))
    link = "https://youtu.be/5X4v_jy4h-E"
    put = lambda body: client.put(f"/api/admin/vendors/{vid}", json=body, headers=h)
    assert put({"video_url": link}).get_json()["vendor"]["video_url"] == link
    assert '"youtube_id":"5X4v_jy4h-E"' in client.get(f"/api/vendors/{vid}").get_data(as_text=True).replace(" ", "")
    assert put({"video_url": "https://vimeo.com/1"}).status_code == 400
    assert put({"video_url": ""}).get_json()["vendor"]["video_url"] is None


def test_locked_vendor_does_not_leak_links(client, app):
    vid = make_vendor(app, make_city(app), "Secret Stall", is_premium=True, video_url="https://youtu.be/5X4v_jy4h-E")
    set_settings(app, premium_enabled=True)
    body = client.get(f"/api/vendors/{vid}").get_data(as_text=True)
    assert "google.com/maps" not in body and "5X4v_jy4h-E" not in body and "Secret" not in body
