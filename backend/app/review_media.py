"""Customer photos and videos on reviews: the rules, and storage on Cloudinary.

Photos are reduced by Cloudinary while they are uploaded, so only the small version is ever stored.
Videos take a moment: the original is uploaded, Cloudinary makes a small MP4 in the background, and once
it exists we keep only that copy (refresh_media). Cloudinary tells us through a signed webhook; if that
can't reach us (localhost, a missed call), looking at the review triggers the same check.

Remote files disappear with their database row: see the listeners at the end of this file.
"""
import json
import threading
import uuid
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager
from datetime import datetime, timedelta

import cloudinary
import cloudinary.api
import cloudinary.uploader
import cloudinary.utils
from cloudinary import exceptions as cloudinary_errors
from flask import current_app, has_app_context
from sqlalchemy import event, update
from sqlalchemy.orm import object_session
from urllib3.util import Timeout

from app import db
from app.models import Rating, ReviewMedia

MAX_PHOTOS = 5
MAX_VIDEOS = 1
MAX_VIDEO_SECONDS = 60
VIDEO_SECONDS_TOLERANCE = 1.0  # a "60 second" recording is often 60.4 s long

FOLDER = "review-media"
CHUNK_BYTES = 6 * 1024 * 1024  # Cloudinary's minimum is 5 MB; only one chunk is in memory at a time

# Only the reduced photo is stored. "best" because Cloudinary compresses once more for each device.
PHOTO_TRANSFORMATION = {"width": 2000, "height": 2000, "crop": "limit", "quality": "auto:best", "flags": "force_strip"}
VIDEO_TRANSFORMATION = {"width": 1280, "height": 1280, "crop": "limit", "quality": "auto",
                        "video_codec": "h264", "audio_codec": "aac", "format": "mp4"}
THUMB_SIZE = {"width": 400, "height": 400, "crop": "fill"}

POLL_INTERVAL = timedelta(seconds=10)         # at most one look at Cloudinary per video in this time
PROCESSING_TIMEOUT = timedelta(minutes=30)    # then the video is marked failed
UPLOAD_ABANDONED = timedelta(minutes=20)      # an "uploading" row this old belongs to a dead request
LEASE = timedelta(minutes=4)                  # longer than the slowest refresh_media run

UPLOAD_TIMEOUT = Timeout(connect=10, read=90)
QUICK_TIMEOUT = Timeout(connect=5, read=15)


class MediaError(Exception):
    """A refusal the client should show: message is written for people."""

    def __init__(self, message, code, status):
        super().__init__(message)
        self.message, self.code, self.status = message, code, status


def _upload_failed():
    return MediaError("We couldn't upload this file. Please try again.", "MEDIA_UPLOAD_FAILED", 502)


# -------------------- CONFIGURATION --------------------

def _credentials():
    config = current_app.config
    return {
        "cloud_name": config.get("CLOUDINARY_CLOUD_NAME") or "",
        "api_key": config.get("CLOUDINARY_API_KEY") or "",
        "api_secret": config.get("CLOUDINARY_API_SECRET") or "",
    }


def media_enabled():
    return all(_credentials().values())


def max_bytes(kind):
    return current_app.config["MAX_REVIEW_PHOTO_BYTES" if kind == "image" else "MAX_REVIEW_VIDEO_BYTES"]


def public_config():
    return {
        "enabled": media_enabled(),
        "max_photos": MAX_PHOTOS,
        "max_photo_bytes": max_bytes("image"),
        "max_videos": MAX_VIDEOS,
        "max_video_bytes": max_bytes("video"),
        "max_video_seconds": MAX_VIDEO_SECONDS,
    }


def visible_media(rating, viewer=None, staff=False):
    """The review's media objects, oldest first. Failed videos are shown only to the review's owner and to staff."""
    sees_failed = staff or (viewer is not None and viewer.id == rating.user_id)
    return [m.to_dict() for m in rating.media
            if m.status != "uploading" and (m.status != "failed" or sees_failed)]


# -------------------- FILE CHECKS --------------------

_HEIF_BRANDS = {b"heic", b"heix", b"heim", b"heis", b"hevc", b"hevx", b"hevm", b"hevs", b"mif1", b"msf1"}
_AVIF_BRANDS = {b"avif", b"avis"}
_MP4_BRANDS = {b"isom", b"iso2", b"iso3", b"iso4", b"iso5", b"iso6", b"iso7", b"iso8", b"iso9",
               b"mp41", b"mp42", b"avc1", b"M4V ", b"M4VH", b"M4VP", b"MSNV"}
# Other formats that also list "isom": audio only files and Canon raw photos.
_NOT_VIDEO_BRANDS = {b"M4A ", b"M4B ", b"M4P ", b"F4A ", b"F4B ", b"crx "}


def detect_file(head):
    """(kind, extension) from the file's own first bytes, or None when we don't accept it."""
    if head.startswith(b"\xff\xd8\xff"):
        return "image", "jpg"
    if head.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image", "png"
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        return "image", "webp"
    if head.startswith(b"\x1a\x45\xdf\xa3"):
        # Matroska (.mkv) starts the same way; the header names the document type.
        return ("video", "webm") if b"webm" in head[:128] else None
    if head[4:8] != b"ftyp":
        return None
    # HEIC, AVIF, MP4 and MOV share this container: the brands tell them apart.
    end = min(int.from_bytes(head[:4], "big"), len(head))
    major = head[8:12]
    brands = {major} | {head[i:i + 4] for i in range(16, end - 3, 4)}
    if major in _HEIF_BRANDS:
        return None if brands & _AVIF_BRANDS else ("image", "heic")
    if major in _AVIF_BRANDS or major in _NOT_VIDEO_BRANDS:
        return None
    if major == b"qt  ":
        return "video", "mov"
    return ("video", "mp4") if brands & _MP4_BRANDS else None


def check_file(stream):
    """Validate type and size of an uploaded stream. Returns (kind, extension); raises MediaError."""
    stream.seek(0)
    head = stream.read(512)
    stream.seek(0, 2)
    size = stream.tell()
    stream.seek(0)
    detected = detect_file(head)
    if detected is None:
        raise MediaError("This file type isn't supported. Please choose a JPG, PNG, WebP or HEIC photo, "
                         "or an MP4, MOV or WebM video.", "UNSUPPORTED_MEDIA", 400)
    if size > max_bytes(detected[0]):
        raise too_large(detected[0])
    return detected


def too_large(kind=None):
    photo, video = max_bytes("image") // (1024 * 1024), max_bytes("video") // (1024 * 1024)
    if kind == "image":
        message = f"This photo is too large. Photos can be up to {photo} MB."
    elif kind == "video":
        message = f"This video is too large. Videos can be up to {video} MB."
    else:
        message = f"This file is too large. Photos can be up to {photo} MB and videos up to {video} MB."
    return MediaError(message, "FILE_TOO_LARGE", 413)


# -------------------- UPLOAD SLOTS --------------------

class UploadSlots:
    """Limits simultaneous uploads, so slow phones can't occupy every server thread (or all the memory)."""

    def __init__(self, total=4, per_user=2):
        self.total, self.per_user = total, per_user
        self._users = []
        self._lock = threading.Lock()

    @contextmanager
    def hold(self, user_id):
        with self._lock:
            if len(self._users) >= self.total or self._users.count(user_id) >= self.per_user:
                raise MediaError("Other uploads are still running. Please try again in a moment.", "RATE_LIMITED", 429)
            self._users.append(user_id)
        try:
            yield
        finally:
            with self._lock:
                self._users.remove(user_id)


upload_slots = UploadSlots()


# -------------------- BACKGROUND WORK --------------------
# Two threads are plenty: the work is only waiting for Cloudinary, no file passes through here.

_executor = ThreadPoolExecutor(max_workers=2, thread_name_prefix="review-media")
_queued = set()
_queued_lock = threading.Lock()


def _run_later(key, func, *args, **kwargs):
    """Run func after the response (at once with REVIEW_MEDIA_INLINE_JOBS). Never raises."""
    app = current_app._get_current_object()

    def job():
        try:
            with app.app_context():
                func(*args, **kwargs)
        except Exception:
            app.logger.exception("Review media job failed")
        finally:
            if key:
                with _queued_lock:
                    _queued.discard(key)

    if key:
        with _queued_lock:
            if key in _queued:
                return
            _queued.add(key)
    if app.config.get("REVIEW_MEDIA_INLINE_JOBS"):
        job()
        return
    try:
        _executor.submit(job)
    except RuntimeError:  # the server is shutting down
        app.logger.warning("Review media job skipped: shutting down")
        if key:
            with _queued_lock:
                _queued.discard(key)


# -------------------- CLOUDINARY CALLS --------------------

def _safe(exc):
    """An exception as log text, without our credentials."""
    text = f"{type(exc).__name__}: {str(exc)[:300]}"
    for value in (_credentials()["api_secret"], _credentials()["api_key"]):
        if value:
            text = text.replace(value, "***")
    return text


def _upload_error(exc, kind):
    current_app.logger.warning("Cloudinary refused a review %s: %s", kind, _safe(exc))
    if isinstance(exc, cloudinary_errors.BadRequest):
        reason = str(exc).lower()
        if "too large" in reason or "megapixel" in reason:
            return MediaError("This photo has too many megapixels. Please choose a smaller one." if kind == "image"
                              else "This video is too large. Please choose a smaller one.", "FILE_TOO_LARGE", 413)
        if any(word in reason for word in ("unsupported", "invalid image file", "invalid video", "corrupt")):
            return MediaError("We couldn't read this file. It may be damaged. Please choose another one.",
                              "UNSUPPORTED_MEDIA", 400)
    return _upload_failed()


def _destroy(public_id, resource_type):
    """Delete a remote file. True when it is gone; problems are logged, never raised."""
    try:
        result = cloudinary.uploader.destroy(public_id, resource_type=resource_type, invalidate=True,
                                             timeout=QUICK_TIMEOUT, **_credentials())
        if result.get("result") in ("ok", "not found"):
            return True
        reason = str(result.get("result"))[:100]
    except Exception as exc:  # whatever happens at Cloudinary must not break our own delete
        reason = _safe(exc)
    current_app.logger.error("Could not delete Cloudinary %s %s: %s", resource_type, public_id, reason)
    return False


def _destroy_all(files):
    for public_id, resource_type in files:
        _destroy(public_id, resource_type)


def _delivery_url(public_id, version, **options):
    url, _ = cloudinary.utils.cloudinary_url(public_id, version=version, secure=True, type="upload",
                                             cloud_name=_credentials()["cloud_name"], **options)
    return url


def _upload_photo(stream, extension, public_id):
    result = cloudinary.uploader.upload(
        stream, resource_type="image", public_id=public_id, format="jpg", transformation=PHOTO_TRANSFORMATION,
        backup=False, filename=f"photo.{extension}", timeout=UPLOAD_TIMEOUT, **_credentials())
    version = result.get("version")
    return {
        "status": "ready",
        "url": _delivery_url(public_id, version, fetch_format="auto", quality="auto"),
        "thumb_url": _delivery_url(public_id, version, fetch_format="auto", quality="auto", gravity="auto", **THUMB_SIZE),
        "width": result.get("width"),
        "height": result.get("height"),
    }


def _upload_video(stream, extension, source_public_id, notify_url):
    result = cloudinary.uploader.upload_large(
        stream, resource_type="video", public_id=source_public_id, chunk_size=CHUNK_BYTES, backup=False,
        filename=f"video.{extension}", timeout=UPLOAD_TIMEOUT, **_credentials()) or {}
    duration = result.get("duration")
    if not duration or not result.get("width"):
        current_app.logger.warning("Cloudinary returned no duration or picture size for a review video")
        raise MediaError("We couldn't read this video. Please choose another one.", "UNSUPPORTED_MEDIA", 400)
    if float(duration) > MAX_VIDEO_SECONDS + VIDEO_SECONDS_TOLERANCE:
        raise MediaError(f"This video is too long. Videos can be up to {MAX_VIDEO_SECONDS} seconds.",
                         "VIDEO_TOO_LONG", 400)
    options = {"eager_notification_url": notify_url} if notify_url else {}
    cloudinary.uploader.explicit(
        source_public_id, type="upload", resource_type="video", eager=[VIDEO_TRANSFORMATION], eager_async=True,
        timeout=QUICK_TIMEOUT, **options, **_credentials())
    return {"status": "processing", "width": result.get("width"), "height": result.get("height"),
            "duration": round(float(duration), 1)}


# -------------------- ADDING A FILE --------------------

def _reserve(rating_id, user_id, kind):
    """Claim a place on the review before the slow upload. Returns (media id, public id, source public id)."""
    # A no-op UPDATE locks the review row on Postgres and SQLite alike: parallel uploads count one by one.
    locked = db.session.execute(
        update(Rating).where(Rating.id == rating_id, Rating.user_id == user_id)
        .values(user_id=Rating.user_id).execution_options(synchronize_session=False)
    ).rowcount
    if not locked:
        db.session.rollback()
        raise MediaError("This review no longer exists.", "NOT_FOUND", 404)

    abandoned_before = datetime.utcnow() - UPLOAD_ABANDONED
    used = 0
    for media in ReviewMedia.query.filter_by(rating_id=rating_id, type=kind).all():
        if media.status == "uploading" and media.created_at < abandoned_before:
            db.session.delete(media)
        elif media.status != "failed":
            used += 1
    if used >= (MAX_PHOTOS if kind == "image" else MAX_VIDEOS):
        db.session.rollback()
        raise MediaError(f"A review can have up to {MAX_PHOTOS} photos." if kind == "image"
                         else "A review can have only one video.", "MEDIA_LIMIT", 400)

    name = f"{FOLDER}/{uuid.uuid4().hex}"
    media = ReviewMedia(rating_id=rating_id, type=kind, status="uploading", public_id=name,
                        source_public_id=f"{name}-original" if kind == "video" else None)
    db.session.add(media)
    db.session.commit()
    reserved = media.id, media.public_id, media.source_public_id
    db.session.close()  # hand the database connection back while the file travels
    return reserved


def _give_up(media_id, files):
    """Drop a reservation and whatever already reached Cloudinary."""
    try:
        db.session.rollback()
        media = db.session.get(ReviewMedia, media_id)
        if media is not None:
            db.session.delete(media)  # the listeners below remove the remote files
            db.session.commit()
            return
    except Exception:
        db.session.rollback()
        current_app.logger.exception("Could not remove review media row %s", media_id)
    _run_later(None, _destroy_all, files)


def add_media(rating_id, user_id, stream, notify_url=None):
    """Check, upload and save one file. Returns the ReviewMedia; raises MediaError."""
    kind, extension = check_file(stream)
    media_id, public_id, source_public_id = _reserve(rating_id, user_id, kind)
    files = _remote_files(kind, public_id, source_public_id)
    try:
        if kind == "image":
            values = _upload_photo(stream, extension, public_id)
        else:
            values = _upload_video(stream, extension, source_public_id, notify_url)
        saved = db.session.execute(
            update(ReviewMedia).where(ReviewMedia.id == media_id, ReviewMedia.status == "uploading")
            .values(created_at=datetime.utcnow(), **values).execution_options(synchronize_session=False)
        ).rowcount
        if not saved:  # the review was deleted meanwhile
            raise MediaError("This review no longer exists.", "NOT_FOUND", 404)
        if kind == "video":
            for old in ReviewMedia.query.filter_by(rating_id=rating_id, type="video", status="failed").all():
                db.session.delete(old)
        db.session.commit()
    except MediaError:
        _give_up(media_id, files)
        raise
    except cloudinary_errors.Error as exc:
        _give_up(media_id, files)
        raise _upload_error(exc, kind) from None
    except Exception:
        _give_up(media_id, files)
        raise
    media = db.session.get(ReviewMedia, media_id)
    if media is None:
        raise MediaError("This review no longer exists.", "NOT_FOUND", 404)
    return media


# -------------------- FINISHING VIDEOS --------------------

def _wants_refresh(media, now):
    if media.lease_until and media.lease_until > now:
        return False
    if media.checked_at and media.checked_at > now - POLL_INTERVAL:
        return False
    if media.status == "uploading":
        return media.created_at < now - UPLOAD_ABANDONED
    return media.status == "processing" or media.source_public_id is not None


def refresh_soon(media_items):
    """Check on unfinished videos in the background. Cheap: safe to call from any page view."""
    now = datetime.utcnow()
    due = [m.id for m in media_items if _wants_refresh(m, now)]
    if due and media_enabled():
        for media_id in due:
            _run_later(("refresh", media_id), refresh_media, media_id)


def handle_notification(payload):
    """A verified message from Cloudinary: finish the video it is about."""
    if not isinstance(payload, dict) or payload.get("notification_type") != "eager" or not payload.get("public_id"):
        return
    media = ReviewMedia.query.filter_by(source_public_id=str(payload["public_id"])).first()
    if media is None or media.status != "processing":
        return
    results = [e for e in payload.get("eager") or [] if isinstance(e, dict)]
    failed = any("failed" in (e.get("status"), e.get("state")) for e in results)
    urls = [e.get("secure_url") for e in results if _is_mp4(e)]
    _run_later(("notify", media.id), refresh_media, media.id, force=True, failed=failed,
               derived_url=urls[0] if urls and not failed else None)


def _is_mp4(derived):
    url = derived.get("secure_url")
    return isinstance(url, str) and url.startswith("https://") and url.split("?")[0].endswith(".mp4")


def _claim(media_id, force):
    """Only one worker (webhook, page view, another server process) handles a video at a time."""
    now = datetime.utcnow()
    query = ReviewMedia.query.filter(
        ReviewMedia.id == media_id,
        db.or_(ReviewMedia.lease_until.is_(None), ReviewMedia.lease_until < now),
        db.or_(
            ReviewMedia.status == "processing",
            db.and_(ReviewMedia.status == "uploading", ReviewMedia.created_at < now - UPLOAD_ABANDONED),
            db.and_(ReviewMedia.status.in_(("ready", "failed")), ReviewMedia.source_public_id.isnot(None)),
        ),
    )
    if not force:
        query = query.filter(db.or_(ReviewMedia.checked_at.is_(None), ReviewMedia.checked_at <= now - POLL_INTERVAL))
    claimed = query.update({"lease_until": now + LEASE, "checked_at": now}, synchronize_session=False)
    db.session.commit()
    return claimed == 1


def refresh_media(media_id, force=False, derived_url=None, failed=False):
    """Move a video forward: processing -> ready / failed, then delete the original. Safe to repeat."""
    if not _claim(media_id, force):
        return
    try:
        media = db.session.get(ReviewMedia, media_id)
        if media is not None and media.status == "uploading":  # its request died half-way
            db.session.delete(media)
            db.session.commit()
            return
        if media is not None and media.status == "processing":
            _finish_video(media, derived_url, failed)
        _drop_original(media_id)
    finally:
        db.session.rollback()
        ReviewMedia.query.filter_by(id=media_id).update({"lease_until": None}, synchronize_session=False)
        db.session.commit()


def _find_derived(source_public_id):
    asset = cloudinary.api.resource(source_public_id, resource_type="video", type="upload",
                                    timeout=QUICK_TIMEOUT, **_credentials())
    return next((d["secure_url"] for d in asset.get("derived") or [] if _is_mp4(d)), None)


def _finish_video(media, derived_url, failed):
    media_id, public_id, source, age = media.id, media.public_id, media.source_public_id, datetime.utcnow() - media.created_at
    db.session.close()  # no open transaction while we wait for Cloudinary

    values = None
    if not failed:
        try:
            derived_url = derived_url or _find_derived(source)
            if derived_url:
                # Same public id every time, so a repeated run overwrites instead of leaving a second copy.
                result = cloudinary.uploader.upload(
                    derived_url, resource_type="video", public_id=public_id, overwrite=True, invalidate=True,
                    backup=False, timeout=UPLOAD_TIMEOUT, **_credentials())
                version = result.get("version")
                values = {
                    "status": "ready",
                    "url": _delivery_url(public_id, version, resource_type="video", format="mp4"),
                    "thumb_url": _delivery_url(public_id, version, resource_type="video", format="jpg",
                                               quality="auto", **THUMB_SIZE),
                    "width": result.get("width"),
                    "height": result.get("height"),
                }
        except cloudinary_errors.NotFound:
            failed = age > timedelta(minutes=2)  # the original is gone (or not listed yet)
        except Exception as exc:
            current_app.logger.warning("Review video %s is not finished yet: %s", media_id, _safe(exc))
    if values is None:
        if not failed and age <= PROCESSING_TIMEOUT:
            return  # still converting: the next check tries again
        current_app.logger.warning("Review video %s could not be converted", media_id)
        values = {"status": "failed"}

    saved = db.session.execute(
        update(ReviewMedia).where(ReviewMedia.id == media_id, ReviewMedia.status == "processing")
        .values(**values).execution_options(synchronize_session=False)
    ).rowcount
    db.session.commit()
    if not saved and db.session.get(ReviewMedia, media_id) is None:
        # Deleted while we were copying: the copy may have been made after the delete's own clean-up.
        _destroy_all(_remote_files("video", public_id, source))


def _drop_original(media_id):
    media = db.session.get(ReviewMedia, media_id)
    if media is None or media.status not in ("ready", "failed") or not media.source_public_id:
        return
    source = media.source_public_id
    db.session.close()
    if _destroy(source, "video"):  # otherwise it stays noted and the next look tries again
        ReviewMedia.query.filter_by(id=media_id).update({"source_public_id": None}, synchronize_session=False)
        db.session.commit()


def notification_is_genuine(raw_body, timestamp, signature):
    """Check Cloudinary's signature over the body exactly as it was received."""
    if not (media_enabled() and timestamp and signature):
        return False
    cloudinary.config(api_secret=_credentials()["api_secret"])  # the SDK check reads its global config
    try:
        return cloudinary.utils.verify_notification_signature(
            raw_body.decode("utf-8"), int(timestamp), signature,
            algorithm="sha256" if len(signature) == 64 else "sha1")  # accounts can use either
    except ValueError:
        return False


def parse_notification(raw_body):
    try:
        return json.loads(raw_body)
    except ValueError:
        return None


# -------------------- REMOTE CLEAN-UP --------------------
# Every ORM delete of a ReviewMedia row (single file, review, vendor, any cascade) ends up here. The
# remote files go only after the database commit, in the background, and never fail the request.

def _remote_files(kind, public_id, source_public_id=None):
    if kind == "image":
        return [(public_id, "image")]
    return [(public_id, "video")] + ([(source_public_id, "video")] if source_public_id else [])


@event.listens_for(ReviewMedia, "after_delete")
def _remember_files(mapper, connection, media):
    object_session(media).info.setdefault("review_media_gone", []).extend(
        _remote_files(media.type, media.public_id, media.source_public_id))


@event.listens_for(db.session, "after_commit")
def _delete_files(session):
    files = session.info.pop("review_media_gone", None)
    if not files or not has_app_context():
        return
    if media_enabled():
        _run_later(None, _destroy_all, files)
    else:
        current_app.logger.error("Cloudinary is not configured; these files stay there: %s",
                                 ", ".join(public_id for public_id, _ in files))


@event.listens_for(db.session, "after_rollback")
def _forget_files(session):
    session.info.pop("review_media_gone", None)
