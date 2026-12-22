"""Photos and videos on reviews. Cloudinary is replaced below its SDK (at the HTTP layer): no network."""
import hashlib
import importlib
import io
import json
import threading
import time
from datetime import datetime, timedelta

import cloudinary.uploader
import cloudinary.utils
import pytest
from sqlalchemy import event

from app import db, review_media
from app.models import Rating, Report, ReviewMedia, User, Vendor
from app.review_media import detect_file
from conftest import (
    PASSWORD, admin_token, auth, build_app, make_city, make_user, make_vendor, set_settings, user_token,
)

KEYS = {"CLOUDINARY_CLOUD_NAME": "demo", "CLOUDINARY_API_KEY": "123456", "CLOUDINARY_API_SECRET": "s3cr3t-value"}
MB = 1024 * 1024


def ftyp(major, *compatible):
    body = major + b"\0\0\0\0" + b"".join(compatible)
    return (len(body) + 8).to_bytes(4, "big") + b"ftyp" + body


JPG = b"\xff\xd8\xff\xe0" + b"j" * 60
PNG = b"\x89PNG\r\n\x1a\n" + b"p" * 60
WEBP = b"RIFF\x10\0\0\0WEBPVP8 " + b"w" * 60
HEIC = ftyp(b"heic", b"mif1", b"heic") + b"h" * 60
MP4 = ftyp(b"isom", b"isom", b"mp42") + b"m" * 60
MOV = ftyp(b"qt  ", b"qt  ") + b"q" * 60
WEBM = b"\x1a\x45\xdf\xa3\x9f\x42\x86\x81\x01\x42\x82\x84webm" + b"w" * 60


class Reply:
    headers = {}

    def __init__(self, status, body):
        self.status, self.data = status, json.dumps(body).encode()


class FakeCloudinary:
    def __init__(self):
        self.assets, self.calls, self.errors = {}, [], {}
        self.duration, self.converted, self.hook = 12.34, False, None

    def names(self, action):
        return [c for c in self.calls if c["action"] == action]

    def finish_conversion(self):
        self.converted = True

    def request(self, method, url, fields=None, headers=None, timeout=None, **_):
        assert url.startswith("https://api.cloudinary.com/v1_1/demo/") and timeout is not None
        path = url.split("/demo/")[1].split("?")[0]
        if method == "GET":
            action, resource_type, public_id = "resource", "video", path.split("/upload/")[1]
            params, file = {}, None
        else:
            resource_type, action = path.split("/")
            params = {k: v for k, v in fields if k != "file"}
            file = dict(fields).get("file")
            signed = {k: v for k, v in params.items() if k not in ("signature", "api_key")}
            assert params["signature"] == cloudinary.utils.api_sign_request(signed, KEYS["CLOUDINARY_API_SECRET"])
            public_id = params["public_id"]
        self.calls.append({"action": action, "type": resource_type, "params": params, "file": file,
                           "public_id": public_id, "headers": headers})
        if self.hook:
            self.hook(action, public_id)
        if action in self.errors:
            status, message = self.errors[action]
            return Reply(status, {"error": {"message": message}})
        key = (resource_type, public_id)
        if action == "destroy":
            return Reply(200, {"result": "ok" if self.assets.pop(key, None) else "not found"})
        if action == "upload":
            size = headers.get("Content-Range")
            if size and int(size.split("-")[1].split("/")[0]) + 1 < int(size.split("/")[1]):
                return Reply(200, {"done": False, "public_id": public_id})
            result = {"public_id": public_id, "version": 1700, "width": 1500, "height": 2000}
            if resource_type == "video":
                result.update(width=720, height=1280, duration=self.duration)
            self.assets[key] = result
            return Reply(200, result)
        if key not in self.assets:
            return Reply(404, {"error": {"message": "Resource not found"}})
        if action == "explicit":
            return Reply(200, {**self.assets[key], "eager": [{"status": "processing"}]})
        derived = [{"transformation": "x", "format": "mp4", "secure_url": self.derived_url(public_id)}]
        return Reply(200, {**self.assets[key], "derived": derived if self.converted else []})

    @staticmethod
    def derived_url(public_id):
        return f"https://res.cloudinary.com/demo/video/upload/x/v1700/{public_id}.mp4"


@pytest.fixture
def cloud(monkeypatch):
    fake = FakeCloudinary()
    monkeypatch.setattr(cloudinary.uploader, "_http", fake)
    monkeypatch.setattr(importlib.import_module("cloudinary.api_client.call_api"), "_http", fake)
    return fake


@pytest.fixture
def app(tmp_path, cloud):
    application = build_app(tmp_path, REVIEW_MEDIA_INLINE_JOBS=True, PUBLIC_API_URL="https://api.example.test", **KEYS)
    yield application
    with application.app_context():
        db.session.remove()
        db.engine.dispose()


class World:
    def __init__(self, app, client):
        self.app, self.client = app, client
        self.city = make_city(app)
        self.vendor = make_vendor(app, self.city, "Chaat Stall")
        self.user = make_user(app)
        self.headers = auth(user_token(app, self.user))
        self.review = self.rate(self.headers)["id"]

    def rate(self, headers=None, vendor=None, text="Tasty"):
        resp = self.client.post(f"/api/vendors/{vendor or self.vendor}/rate",
                                json={"rating": 4, "review_text": text}, headers=headers or {})
        assert resp.status_code == 200, resp.get_json()
        return resp.get_json()["review"]

    def upload(self, data=JPG, name="a.jpg", review=None, headers=None, **kw):
        return self.client.post(f"/api/reviews/{review or self.review}/media", data={"file": (io.BytesIO(data), name)},
                                headers=self.headers if headers is None else headers,
                                content_type="multipart/form-data", **kw)

    def media(self, headers=None):
        return self.client.get(f"/api/reviews/{self.review}/media", headers=headers or {})

    def rows(self):
        with self.app.app_context():
            return [(m.type, m.status) for m in ReviewMedia.query.order_by(ReviewMedia.id)]

    def edit(self, **values):
        with self.app.app_context():
            ReviewMedia.query.update(values)
            db.session.commit()

    def next_poll(self):
        self.edit(checked_at=None)
        return self.media()

    def notify(self, payload=None, secret=KEYS["CLOUDINARY_API_SECRET"], timestamp=None, algorithm=hashlib.sha1):
        if payload is None:
            with self.app.app_context():
                source = ReviewMedia.query.first().source_public_id
            payload = {"notification_type": "eager", "public_id": source,
                       "eager": [{"secure_url": FakeCloudinary.derived_url(source), "format": "mp4"}]}
        body = json.dumps(payload, indent=1)  # odd spacing: the signature covers the raw bytes
        timestamp = str(timestamp or int(time.time()))
        return self.client.post("/api/review-media/notify", data=body, content_type="application/json", headers={
            "X-Cld-Timestamp": timestamp, "X-Cld-Signature": algorithm((body + timestamp + secret).encode()).hexdigest()})


@pytest.fixture
def world(app, client):
    return World(app, client)


def refused(resp, status, code):
    body = resp.get_json()
    assert (resp.status_code, body["code"], body["success"]) == (status, code, False), body
    assert body["error"]


# -------------------- file types --------------------

@pytest.mark.parametrize("head, expected", [
    (JPG, ("image", "jpg")), (PNG, ("image", "png")), (WEBP, ("image", "webp")), (HEIC, ("image", "heic")),
    (ftyp(b"mif1", b"mif1", b"heic"), ("image", "heic")), (ftyp(b"msf1", b"hevc"), ("image", "heic")),
    (MP4, ("video", "mp4")), (ftyp(b"mp42", b"mp42", b"isom"), ("video", "mp4")),
    (ftyp(b"M4V ", b"M4V "), ("video", "mp4")), (ftyp(b"XAVC", b"XAVC", b"mp42"), ("video", "mp4")),
    (MOV, ("video", "mov")), (WEBM, ("video", "webm")),
    (ftyp(b"avif", b"avif", b"mif1"), None), (ftyp(b"mif1", b"mif1", b"avif"), None),
    (ftyp(b"M4A ", b"M4A ", b"isom"), None), (ftyp(b"crx ", b"crx ", b"isom"), None),
    (b"\x1a\x45\xdf\xa3\x42\x82\x88matroska" + b"x" * 50, None),
    (b"GIF89a" + b"g" * 60, None), (b"<svg onload=alert(1)>", None), (b"%PDF-1.7", None), (b"", None), (b"\xff", None),
    (ftyp(b"evil") + b"isomisom", None),
])
def test_detects_the_type_from_the_bytes(head, expected):
    assert detect_file(head) == expected


def test_refuses_other_files_whatever_their_name(world, cloud):
    refused(world.upload(b"GIF89a" + b"x" * 50, "photo.jpg"), 400, "UNSUPPORTED_MEDIA")
    refused(world.upload(b"", "photo.jpg"), 400, "UNSUPPORTED_MEDIA")
    assert cloud.calls == [] and world.rows() == []


# -------------------- photos --------------------

def test_photo_upload(world, cloud):
    resp = world.upload(HEIC, "IMG_1.HEIC")
    assert resp.status_code == 201
    media = resp.get_json()["media"]
    assert set(media) == {"id", "type", "status", "url", "thumb_url", "width", "height", "duration"}
    assert (media["type"], media["status"], media["width"], media["height"], media["duration"]) == (
        "image", "ready", 1500, 2000, None)
    assert media["url"].startswith("https://res.cloudinary.com/demo/image/upload/f_auto,q_auto/v1700/review-media/")
    assert "c_fill,f_auto,g_auto,h_400,q_auto,w_400" in media["thumb_url"]

    params = cloud.calls[0]["params"]
    assert params["transformation"] == "c_limit,fl_force_strip,h_2000,q_auto:best,w_2000"
    assert params["format"] == "jpg" and params["backup"] == "0"
    assert cloud.calls[0]["file"][1] == HEIC and "IMG_1" not in cloud.calls[0]["file"][0]


def test_media_is_shown_with_the_review(world, client, app):
    first, second = world.upload().get_json()["media"], world.upload(PNG).get_json()["media"]
    page = client.get(f"/api/vendors/{world.vendor}").get_json()
    assert page["reviews"][0]["media"] == [first, second]
    assert world.media().get_json() == {"success": True, "media": [first, second]}
    assert world.rate(world.headers)["media"] == [first, second]  # rating again keeps the files
    mine = client.get("/api/user/reviews", headers=world.headers).get_json()["reviews"]
    assert mine[0]["media"] == [first, second]
    staff = client.get("/api/admin/reviews", headers=auth(admin_token(client, app))).get_json()["reviews"]
    assert staff[0]["media"] == [first, second]


def test_reviews_without_files_have_an_empty_list(world, client):
    world.rate()  # guest
    assert [r["media"] for r in client.get(f"/api/vendors/{world.vendor}").get_json()["reviews"]] == [[], []]


def test_media_is_loaded_without_a_query_per_review(world, client, app):
    def queries():
        seen = []
        with app.app_context():
            engine = db.engine
        listener = lambda *args: seen.append(args[2])  # noqa: E731
        event.listen(engine, "before_cursor_execute", listener)
        client.get(f"/api/vendors/{world.vendor}")
        event.remove(engine, "before_cursor_execute", listener)
        return len(seen)

    world.upload()
    before = queries()
    for n in range(4):
        user = make_user(app, email=f"u{n}@example.com")
        headers = auth(user_token(app, user))
        review = world.rate(headers)["id"]
        assert world.upload(review=review, headers=headers).status_code == 201
    assert queries() == before


# -------------------- permissions --------------------

def test_only_the_review_owner_may_add_or_delete(world, client, app):
    media = world.upload().get_json()["media"]["id"]
    other = auth(user_token(app, make_user(app, email="other@example.com")))
    guest_review = world.rate()["id"]
    refused(world.upload(headers={}), 401, "UNAUTHORIZED")
    refused(world.upload(headers=other), 403, "FORBIDDEN")
    refused(world.upload(review=guest_review), 403, "FORBIDDEN")
    refused(world.upload(review=9999), 404, "NOT_FOUND")
    for headers, status, code in (({}, 401, "UNAUTHORIZED"), (other, 403, "FORBIDDEN")):
        refused(client.delete(f"/api/reviews/{world.review}/media/{media}", headers=headers), status, code)
        refused(client.delete(f"/api/reviews/{world.review}", headers=headers), status, code)
    refused(client.delete(f"/api/reviews/{guest_review}", headers=world.headers), 403, "FORBIDDEN")
    assert world.rows() == [("image", "ready")]


def test_a_file_is_only_deleted_through_its_own_review(world, client, app):
    media = world.upload().get_json()["media"]["id"]
    other = auth(user_token(app, make_user(app, email="other@example.com")))
    others_review = world.rate(other)["id"]
    refused(client.delete(f"/api/reviews/{others_review}/media/{media}", headers=other), 404, "NOT_FOUND")
    assert world.rows() == [("image", "ready")]


def test_locked_vendors_never_leak_media(world, client, app):
    url = world.upload().get_json()["media"]["url"]
    with app.app_context():
        db.session.get(Vendor, world.vendor).is_premium = True
        db.session.commit()
    set_settings(app, premium_enabled=True)
    refused(world.media(), 403, "PREMIUM_REQUIRED")
    refused(world.media(world.headers), 403, "PREMIUM_REQUIRED")
    refused(world.upload(), 403, "PREMIUM_REQUIRED")
    page = client.get(f"/api/vendors/{world.vendor}", headers=world.headers)
    mine = client.get("/api/user/reviews", headers=world.headers)
    assert page.get_json()["reviews"] == [] and mine.get_json()["reviews"][0]["media"] == []
    assert url not in page.text + mine.text
    member = auth(user_token(app, make_user(app, email="m@example.com", premium_days=5)))
    assert len(world.media(member).get_json()["media"]) == 1


def test_hidden_vendors_never_leak_media(world, client, app):
    world.upload()
    with app.app_context():
        db.session.get(Vendor, world.vendor).verified_status = "rejected"
        db.session.commit()
    refused(world.media(), 404, "NOT_FOUND")
    refused(world.upload(), 404, "NOT_FOUND")
    assert client.get("/api/user/reviews", headers=world.headers).get_json()["reviews"][0]["media"] == []
    assert client.delete(f"/api/reviews/{world.review}", headers=world.headers).status_code == 200


# -------------------- limits --------------------

def test_count_limits(world):
    for _ in range(5):
        assert world.upload().status_code == 201
    refused(world.upload(), 400, "MEDIA_LIMIT")
    assert world.upload(MP4).status_code == 201
    refused(world.upload(MOV), 400, "MEDIA_LIMIT")
    assert len(world.rows()) == 6


def test_parallel_uploads_can_not_pass_the_limit(world, cloud, app, monkeypatch):
    monkeypatch.setattr(review_media, "upload_slots", review_media.UploadSlots(total=20, per_user=20))
    cloud.hook = lambda action, public_id: time.sleep(0.2)
    codes, start = [], threading.Barrier(8)

    def send():
        start.wait()
        resp = app.test_client().post(f"/api/reviews/{world.review}/media", data={"file": (io.BytesIO(MP4), "a.mp4")},
                                      headers=world.headers, content_type="multipart/form-data")
        codes.append(resp.status_code)

    threads = [threading.Thread(target=send) for _ in range(8)]
    [t.start() for t in threads]
    [t.join() for t in threads]
    assert sorted(codes) == [201] + [400] * 7
    assert world.rows() == [("video", "processing")]


def test_size_limits_use_the_real_size(world, app, cloud):
    app.config.update(MAX_REVIEW_PHOTO_BYTES=2 * MB, MAX_REVIEW_VIDEO_BYTES=3 * MB)
    assert world.upload(JPG + b"x" * (2 * MB - len(JPG))).status_code == 201
    refused(world.upload(JPG + b"x" * (2 * MB)), 413, "FILE_TOO_LARGE")
    assert world.upload(MP4 + b"x" * (3 * MB - len(MP4))).status_code == 201
    refused(world.upload(MP4 + b"x" * (3 * MB)), 413, "FILE_TOO_LARGE")
    refused(world.upload(MP4 + b"x" * (5 * MB)), 413, "FILE_TOO_LARGE")  # over the request limit
    assert len(world.rows()) == 2


def test_one_file_per_request(world):
    url = f"/api/reviews/{world.review}/media"
    refused(world.client.post(url, headers=world.headers), 400, "VALIDATION")
    two = {"file": [(io.BytesIO(JPG), "a.jpg"), (io.BytesIO(JPG), "b.jpg")]}
    refused(world.client.post(url, data=two, headers=world.headers), 400, "VALIDATION")


def test_busy_server_answers_at_once(world):
    slots = review_media.upload_slots
    with slots.hold(world.user), slots.hold(world.user):
        refused(world.upload(), 429, "RATE_LIMITED")
    with slots.hold(-1), slots.hold(-2), slots.hold(-3), slots.hold(-4):
        refused(world.upload(), 429, "RATE_LIMITED")
    assert world.upload().status_code == 201


def test_rate_limit_leaves_room_for_retries_but_ends(tmp_path, cloud):
    app = build_app(tmp_path, RATELIMIT_ENABLED=True, REVIEW_MEDIA_INLINE_JOBS=True, **KEYS)
    world = World(app, app.test_client())
    answers = [world.upload(b"nope").status_code for _ in range(61)]
    assert answers == [400] * 60 + [429]
    refused(world.upload(), 429, "RATE_LIMITED")


# -------------------- videos --------------------

def test_video_becomes_ready_through_polling(world, cloud):
    media = world.upload(MOV, "clip.mov").get_json()["media"]
    assert (media["type"], media["status"], media["url"], media["thumb_url"], media["duration"]) == (
        "video", "processing", None, None, 12.3)
    explicit = cloud.names("explicit")[0]["params"]
    assert explicit["eager"] == "ac_aac,c_limit,h_1280,q_auto,vc_h264,w_1280/mp4"
    assert explicit["eager_async"] == "1"
    assert explicit["eager_notification_url"] == "https://api.example.test/api/review-media/notify"
    assert "transformation" not in cloud.names("upload")[0]["params"]

    assert world.media().get_json()["media"][0]["status"] == "processing"
    cloud.finish_conversion()
    world.media()
    assert len(cloud.names("resource")) == 1  # throttled: asked Cloudinary once, not on every poll
    world.next_poll()
    done = world.media().get_json()["media"][0]
    assert done["status"] == "ready" and done["id"] == media["id"]
    assert done["url"].startswith("https://res.cloudinary.com/demo/video/upload/v1700/review-media/")
    assert done["url"].endswith(".mp4") and "original" not in done["url"]
    assert "c_fill,h_400,q_auto,w_400" in done["thumb_url"] and done["thumb_url"].endswith(".jpg")
    # The original is gone, only the reduced copy is left.
    assert len(cloud.assets) == 1 and not any("original" in pid for _, pid in cloud.assets)
    calls = len(cloud.calls)
    world.next_poll()
    assert len(cloud.calls) == calls


def test_video_becomes_ready_when_someone_opens_the_vendor(world, cloud, client):
    world.upload(MP4)
    cloud.finish_conversion()
    client.get(f"/api/vendors/{world.vendor}")
    page = client.get(f"/api/vendors/{world.vendor}").get_json()
    assert page["reviews"][0]["media"][0]["status"] == "ready"


@pytest.mark.parametrize("algorithm", [hashlib.sha1, hashlib.sha256])
def test_video_becomes_ready_through_the_webhook(world, cloud, algorithm):
    world.upload(MP4)
    world.media()  # a poll a moment ago doesn't hold the webhook up
    assert world.notify(algorithm=algorithm).status_code == 200
    assert world.rows() == [("video", "ready")]
    assert world.notify({"notification_type": "eager", "public_id": "unknown"}).status_code == 200
    assert world.notify({"notification_type": "upload"}).status_code == 200
    assert world.notify(["odd"]).status_code == 200


def test_webhook_twice_does_the_work_once(world, cloud):
    world.upload(MP4)
    with world.app.app_context():
        source = ReviewMedia.query.first().source_public_id
    payload = {"notification_type": "eager", "public_id": source,
               "eager": [{"secure_url": FakeCloudinary.derived_url(source)}]}
    assert world.notify(payload).status_code == world.notify(payload).status_code == 200
    assert len(cloud.names("upload")) == 2 and len(cloud.assets) == 1


def test_webhook_needs_a_valid_signature(world, client):
    world.upload(MP4)
    refused(world.notify(secret="wrong"), 401, "UNAUTHORIZED")
    refused(world.notify(timestamp=int(time.time()) - 8000), 401, "UNAUTHORIZED")
    refused(world.notify(timestamp="soon"), 401, "UNAUTHORIZED")
    refused(client.post("/api/review-media/notify", json={}), 401, "UNAUTHORIZED")
    assert world.rows() == [("video", "processing")]


def test_webhook_and_poll_at_the_same_time(world, cloud, app):
    media_id = world.upload(MP4).get_json()["media"]["id"]
    cloud.finish_conversion()
    cloud.hook = lambda action, public_id: time.sleep(0.05)
    start = threading.Barrier(5)

    def finish():
        start.wait()
        with app.app_context():
            review_media.refresh_media(media_id, force=True)

    threads = [threading.Thread(target=finish) for _ in range(5)]
    [t.start() for t in threads]
    [t.join() for t in threads]
    assert world.rows() == [("video", "ready")]
    assert len(cloud.names("upload")) == 2 and len(cloud.names("destroy")) == 1
    assert len(cloud.assets) == 1


def test_too_long_video(world, cloud):
    cloud.duration = 61.5
    refused(world.upload(MP4), 400, "VIDEO_TOO_LONG")
    assert world.rows() == [] and cloud.assets == {} and cloud.names("explicit") == []
    cloud.duration = 60.7
    assert world.upload(MP4).status_code == 201


def test_unreadable_video(world, cloud):
    cloud.duration = None
    refused(world.upload(MP4), 400, "UNSUPPORTED_MEDIA")
    assert world.rows() == [] and cloud.assets == {}


def test_large_videos_travel_in_chunks(world, cloud):
    data = MP4 + b"x" * (13 * MB)
    assert world.upload(data).status_code == 201
    parts = cloud.names("upload")
    assert [len(p["file"][1]) for p in parts] == [6 * MB, 6 * MB, len(data) - 12 * MB]
    assert b"".join(p["file"][1] for p in parts) == data
    assert len({p["headers"]["X-Unique-Upload-Id"] for p in parts}) == 1


def test_failed_conversion_does_not_block_a_new_video(world, cloud):
    world.upload(MP4)
    with world.app.app_context():
        source = ReviewMedia.query.first().source_public_id
    world.notify({"notification_type": "eager", "public_id": source, "eager": [{"status": "failed", "reason": "x"}]})
    failed = world.media(world.headers).get_json()["media"][0]
    assert failed["status"] == "failed" and failed["url"] is None and cloud.assets == {}
    assert world.upload(MP4).status_code == 201
    assert world.rows() == [("video", "processing")]  # the failed one made room


def test_failed_videos_are_shown_only_to_the_owner_and_staff(world, client, app):
    def statuses(headers):
        page = client.get(f"/api/vendors/{world.vendor}", headers=headers).get_json()
        lists = page["reviews"][0]["media"], world.media(headers).get_json()["media"]
        assert lists[0] == lists[1]
        return [m["status"] for m in lists[0]]

    other = auth(user_token(app, make_user(app, email="other@example.com")))
    staff = auth(admin_token(client, app, role="moderator"))
    world.upload()
    world.upload(MP4)
    for headers in ({}, other, world.headers):
        assert statuses(headers) == ["ready", "processing"]
    with app.app_context():
        ReviewMedia.query.filter_by(type="video").update({"status": "failed", "source_public_id": None})
        db.session.commit()
    assert statuses({}) == statuses(other) == ["ready"]
    assert statuses(world.headers) == ["ready", "failed"]
    assert [m["status"] for m in world.rate(world.headers)["media"]] == ["ready", "failed"]
    mine = client.get("/api/user/reviews", headers=world.headers).get_json()["reviews"][0]["media"]
    listed = client.get("/api/admin/reviews", headers=staff).get_json()["reviews"][0]["media"]
    assert [m["status"] for m in mine] == [m["status"] for m in listed] == ["ready", "failed"]


def test_conversion_gives_up_after_half_an_hour(world, cloud):
    world.upload(MP4)
    world.edit(created_at=datetime.utcnow() - timedelta(minutes=29))
    world.next_poll()
    assert world.rows() == [("video", "processing")]
    world.edit(created_at=datetime.utcnow() - timedelta(minutes=31))
    world.next_poll()
    assert world.rows() == [("video", "failed")] and cloud.assets == {}


def test_cloudinary_trouble_while_finishing_is_retried(world, cloud):
    world.upload(MP4)
    cloud.finish_conversion()
    cloud.errors["upload"] = (500, "oops")
    world.next_poll()
    assert world.rows() == [("video", "processing")]
    cloud.errors = {"destroy": (500, "oops")}
    world.next_poll()
    assert world.rows() == [("video", "ready")] and len(cloud.assets) == 2  # original not deleted yet
    cloud.errors = {}
    world.next_poll()
    assert len(cloud.assets) == 1


def test_video_deleted_while_it_is_being_finished(world, cloud, app):
    media_id = world.upload(MP4).get_json()["media"]["id"]
    cloud.finish_conversion()

    def delete_meanwhile(action, public_id):
        if action == "upload":
            cloud.hook = None
            world.client.delete(f"/api/reviews/{world.review}/media/{media_id}", headers=world.headers)

    cloud.hook = delete_meanwhile
    with app.app_context():
        review_media.refresh_media(media_id)
    assert world.rows() == [] and cloud.assets == {}


# -------------------- Cloudinary problems --------------------

@pytest.mark.parametrize("error, status, code", [
    ((500, "General Error"), 502, "MEDIA_UPLOAD_FAILED"),
    ((401, "Invalid api_key 123456"), 502, "MEDIA_UPLOAD_FAILED"),
    ((400, "Invalid image file"), 400, "UNSUPPORTED_MEDIA"),
    ((400, "Image size too large. Maximum is 25 megapixels"), 413, "FILE_TOO_LARGE"),
    ((400, "Invalid transformation"), 502, "MEDIA_UPLOAD_FAILED"),
])
def test_upload_errors(world, cloud, caplog, error, status, code):
    cloud.errors["upload"] = error
    resp = world.upload()
    refused(resp, status, code)
    assert world.rows() == []
    for secret in ("123456", KEYS["CLOUDINARY_API_SECRET"]):
        assert secret not in caplog.text + resp.text


def test_failed_conversion_request_leaves_nothing_behind(world, cloud):
    cloud.errors["explicit"] = (500, "oops")
    refused(world.upload(MP4), 502, "MEDIA_UPLOAD_FAILED")
    assert world.rows() == [] and cloud.assets == {}


def test_database_failure_after_the_upload_removes_the_file(world, cloud, app, monkeypatch):
    app.config["PROPAGATE_EXCEPTIONS"] = False
    monkeypatch.setattr(review_media, "_delivery_url", lambda *a, **k: object())  # can't be stored
    resp = world.upload()
    assert resp.status_code == 500 and resp.get_json()["success"] is False
    assert len(cloud.names("upload")) == 1 and cloud.assets == {} and world.rows() == []


def test_review_deleted_during_the_upload(world, cloud):
    def delete_meanwhile(action, public_id):
        if action == "upload":
            cloud.hook = None
            assert world.client.delete(f"/api/reviews/{world.review}", headers=world.headers).status_code == 200

    cloud.hook = delete_meanwhile
    refused(world.upload(), 404, "NOT_FOUND")
    assert world.rows() == [] and cloud.assets == {}


def test_places_of_interrupted_uploads_are_freed(world, app):
    with app.app_context():
        db.session.add(ReviewMedia(rating_id=world.review, type="video", status="uploading",
                                   public_id="review-media/x", source_public_id="review-media/x-original"))
        db.session.commit()
    assert world.media().get_json()["media"] == []  # never shown
    refused(world.upload(MP4), 400, "MEDIA_LIMIT")
    world.edit(created_at=datetime.utcnow() - timedelta(minutes=21))
    assert world.upload(MP4).status_code == 201
    assert world.rows() == [("video", "processing")]


def test_not_configured(tmp_path, cloud):
    app = build_app(tmp_path, **{**KEYS, "CLOUDINARY_API_SECRET": ""})
    world = World(app, app.test_client())
    refused(world.upload(), 503, "MEDIA_NOT_CONFIGURED")
    refused(world.notify({"notification_type": "eager"}), 503, "MEDIA_NOT_CONFIGURED")
    assert app.test_client().get("/api/app/config").get_json()["review_media"]["enabled"] is False
    assert app.test_client().get(f"/api/vendors/{world.vendor}").get_json()["reviews"][0]["media"] == []
    assert cloud.calls == []


def test_app_config(client):
    assert client.get("/api/app/config").get_json()["review_media"] == {
        "enabled": True, "max_photos": 5, "max_photo_bytes": 10 * MB, "max_videos": 1, "max_video_bytes": 50 * MB,
        "max_video_seconds": 60}


# -------------------- deleting --------------------

def fill(world):
    assert world.upload().status_code == world.upload(PNG).status_code == world.upload(MP4).status_code == 201


def test_owner_deletes_one_file(world, client, cloud):
    media = world.upload().get_json()["media"]["id"]
    world.upload()
    url = f"/api/reviews/{world.review}/media/{media}"
    assert client.delete(url, headers=world.headers).get_json() == {"success": True}
    assert len(world.rows()) == len(cloud.assets) == 1
    destroyed = cloud.names("destroy")[0]
    assert destroyed["type"] == "image" and destroyed["params"]["invalidate"] == "1"
    refused(client.delete(url, headers=world.headers), 404, "NOT_FOUND")


def test_owner_deletes_the_review(world, client, cloud):
    fill(world)
    world.rate()  # a guest's 4 stars stay
    resp = client.delete(f"/api/reviews/{world.review}", headers=world.headers)
    assert resp.get_json() == {"success": True, "avg_rating": 4.0, "total_ratings": 1}
    assert world.rows() == [] and cloud.assets == {}
    assert {c["type"] for c in cloud.names("destroy")} == {"image", "video"}


def test_every_other_delete_removes_the_files_too(world, client, app, cloud):
    staff = auth(admin_token(client, app))
    fill(world)
    assert client.delete(f"/api/admin/reviews/{world.review}", headers=staff).status_code == 200
    assert world.rows() == [] and cloud.assets == {}

    world.review = world.rate(world.headers)["id"]
    fill(world)
    with app.app_context():
        report = Report(target_type="review", target_id=world.review, reason="bad")
        db.session.add(report)
        db.session.commit()
        report_id = report.id
    assert client.post(f"/api/admin/reports/{report_id}/take-down", headers=staff).status_code == 200
    assert world.rows() == [] and cloud.assets == {}

    world.review = world.rate(world.headers)["id"]
    fill(world)
    assert client.delete(f"/api/admin/vendors/{world.vendor}", headers=staff).status_code == 200
    assert world.rows() == [] and cloud.assets == {}


def test_delete_works_when_cloudinary_is_down(world, client, cloud):
    world.upload()
    cloud.errors["destroy"] = (500, "down")
    assert client.delete(f"/api/reviews/{world.review}", headers=world.headers).status_code == 200
    assert world.rows() == []


def test_nothing_is_removed_when_the_delete_is_rolled_back(world, app, cloud):
    world.upload()
    with app.app_context():
        db.session.delete(ReviewMedia.query.first())
        db.session.flush()
        db.session.rollback()
        db.session.commit()
    assert len(world.rows()) == len(cloud.assets) == 1


def test_account_deletion_keeps_the_review_and_its_files(world, client, app, cloud):
    world.upload()
    resp = client.delete("/api/auth/account", json={"current_password": PASSWORD}, headers=world.headers)
    assert resp.status_code == 200
    with app.app_context():
        assert db.session.get(User, world.user) is None and db.session.get(Rating, world.review).user_id is None
    assert len(world.media().get_json()["media"]) == 1 and len(cloud.assets) == 1


# -------------------- admin --------------------

def test_admin_edits_the_text_only(world, client, app):
    staff = auth(admin_token(client, app, role="moderator"))
    url = f"/api/admin/reviews/{world.review}"
    resp = client.put(url, json={"review_text": "  Fixed ", "rating_value": 1}, headers=staff)
    assert resp.status_code == 200 and resp.get_json()["message"]
    assert resp.get_json()["review"] == {"id": world.review, "review_text": "Fixed"}
    review = client.get(f"/api/vendors/{world.vendor}").get_json()["reviews"][0]
    assert (review["review_text"], review["rating_value"]) == ("Fixed", 4)
    assert client.put(url, json={"review_text": "x" * 1000}, headers=staff).status_code == 200
    for bad in ({"review_text": "x" * 1001}, {}, {"review_text": 5}, ["x"]):
        refused(client.put(url, json=bad, headers=staff), 400, "VALIDATION")
    assert client.put(url, json={"review_text": ""}, headers=staff).get_json()["review"]["review_text"] is None
    assert client.put("/api/admin/reviews/999", json={"review_text": "x"}, headers=staff).status_code == 404


def test_admin_removes_one_file(world, client, app, cloud):
    media = world.upload().get_json()["media"]["id"]
    support = auth(admin_token(client, app, role="support"))
    staff = auth(admin_token(client, app, role="moderator"))
    url = f"/api/admin/reviews/{world.review}/media/{media}"
    assert client.delete(url).status_code == 401
    assert client.delete(url, headers=world.headers).status_code == 401
    assert client.delete(url, headers=support).status_code == 403
    assert client.put(f"/api/admin/reviews/{world.review}", json={"review_text": "x"}, headers=support).status_code == 403
    assert client.delete(f"/api/admin/reviews/999/media/{media}", headers=staff).status_code == 404
    assert client.delete(url, headers=staff).get_json()["message"]
    assert world.rows() == [] and cloud.assets == {}


# -------------------- background thread --------------------

def test_jobs_run_after_the_response_in_the_real_background_thread(world, client, app, cloud):
    def eventually(check):
        deadline = time.time() + 20
        while not check() and time.time() < deadline:
            time.sleep(0.05)
        assert check()

    app.config["REVIEW_MEDIA_INLINE_JOBS"] = False
    media = world.upload(MP4).get_json()["media"]["id"]
    cloud.finish_conversion()
    assert world.media().get_json()["media"][0]["status"] == "processing"
    eventually(lambda: world.rows() == [("video", "ready")] and len(cloud.assets) == 1)
    client.delete(f"/api/reviews/{world.review}/media/{media}", headers=world.headers)
    eventually(lambda: cloud.assets == {})
