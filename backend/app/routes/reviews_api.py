"""Reviews after they are posted: photos and videos, and deleting your own review."""
from flask import Blueprint, current_app, jsonify, request
from sqlalchemy import update
from werkzeug.exceptions import RequestEntityTooLarge

from app import db, limiter, review_media
from app.helpers import (
    api_error, get_optional_user, public_vendor_query, recompute_vendor_rating, token_required, user_or_ip_key,
)
from app.models import Rating, ReviewMedia, Vendor
from app.serializers import vendor_is_locked

reviews_api = Blueprint("reviews_api", __name__, url_prefix="/api")

MULTIPART_OVERHEAD_BYTES = 1024 * 1024


@reviews_api.after_request
def _mark_errors(resp):
    """Errors on these endpoints are {"success": false, "error", "code"}, also the shared ones (401, 429...)."""
    if resp.status_code >= 400 and resp.is_json:
        body = resp.get_json(silent=True)
        if isinstance(body, dict) and "error" in body and "success" not in body:
            resp.set_data(current_app.json.dumps({"success": False, **body}))
    return resp


@reviews_api.errorhandler(review_media.MediaError)
def _media_error(err):
    return api_error(err.message, err.code, err.status)


def _not_found():
    return api_error("This review no longer exists.", "NOT_FOUND", 404)


def _not_yours():
    return api_error("You can only change your own review.", "FORBIDDEN", 403)


def _hidden_reason(review, viewer):
    """The same rules as the vendor page: an error response when this viewer may not see the review."""
    vendor = public_vendor_query().filter(Vendor.id == review.vendor_id).first()
    if vendor is None:
        return _not_found()
    if vendor_is_locked(vendor, viewer):
        return api_error("This hidden gem is part of Premium.", "PREMIUM_REQUIRED", 403)
    return None


def _notify_url():
    base = current_app.config.get("PUBLIC_API_URL") or request.url_root.rstrip("/")
    # Cloudinary can't call a local address; the app then finds out by checking (refresh_soon).
    return f"{base}/api/review-media/notify" if base.startswith("https://") else None


@reviews_api.route("/reviews/<int:review_id>/media", methods=["GET"])
@limiter.limit("120 per minute", key_func=user_or_ip_key)
def list_media(review_id):
    review = db.session.get(Rating, review_id)
    if review is None:
        return _not_found()
    viewer = get_optional_user()
    refused = _hidden_reason(review, viewer)
    if refused:
        return refused
    media = review_media.visible_media(review, viewer)
    review_media.refresh_soon(review.media)
    return jsonify({"success": True, "media": media})


@reviews_api.route("/reviews/<int:review_id>/media", methods=["POST"])
@limiter.limit("60 per hour", key_func=user_or_ip_key)
@token_required
def add_media(current_user, review_id):
    if not review_media.media_enabled():
        return api_error("Adding photos and videos isn't available right now.", "MEDIA_NOT_CONFIGURED", 503)
    review = db.session.get(Rating, review_id)
    if review is None:
        return _not_found()
    if review.user_id != current_user.id:
        return _not_yours()
    refused = _hidden_reason(review, current_user)
    if refused:
        return refused

    user_id = current_user.id
    db.session.close()  # receiving the file can take minutes on a slow phone: don't sit on a connection
    with review_media.upload_slots.hold(user_id):
        # Reading request.files receives the body; werkzeug keeps it on disk, not in memory.
        request.max_content_length = review_media.max_bytes("video") + MULTIPART_OVERHEAD_BYTES
        try:
            files = request.files.getlist("file")
        except RequestEntityTooLarge:
            raise review_media.too_large() from None
        if len(files) != 1:
            return api_error("Please choose one file at a time." if files else "Please choose a photo or video.",
                             "VALIDATION", 400)
        media = review_media.add_media(review_id, user_id, files[0].stream, notify_url=_notify_url())
    return jsonify({"success": True, "media": media.to_dict()}), 201


@reviews_api.route("/reviews/<int:review_id>/media/<int:media_id>", methods=["DELETE"])
@limiter.limit("120 per hour", key_func=user_or_ip_key)
@token_required
def delete_media(current_user, review_id, media_id):
    review = db.session.get(Rating, review_id)
    if review is None:
        return _not_found()
    if review.user_id != current_user.id:
        return _not_yours()
    media = ReviewMedia.query.filter_by(id=media_id, rating_id=review.id).first()
    if media is None:
        return api_error("This file was already removed.", "NOT_FOUND", 404)
    db.session.delete(media)
    db.session.commit()
    return jsonify({"success": True})


@reviews_api.route("/reviews/<int:review_id>", methods=["DELETE"])
@limiter.limit("60 per hour", key_func=user_or_ip_key)
@token_required
def delete_own_review(current_user, review_id):
    review = db.session.get(Rating, review_id)
    if review is None:
        return _not_found()
    if review.user_id != current_user.id:
        return _not_yours()
    # Lock the review first, so an upload can't attach a file to it half-way through the delete.
    db.session.execute(update(Rating).where(Rating.id == review.id).values(user_id=Rating.user_id)
                       .execution_options(synchronize_session=False))
    vendor = review.vendor
    db.session.delete(review)
    db.session.flush()
    recompute_vendor_rating(vendor)
    db.session.commit()
    return jsonify({"success": True, "avg_rating": vendor.avg_rating, "total_ratings": vendor.total_ratings})


@reviews_api.route("/review-media/notify", methods=["POST"])
def cloudinary_notification():
    if not review_media.media_enabled():
        return api_error("Not configured", "MEDIA_NOT_CONFIGURED", 503)
    raw = request.get_data(cache=False)
    if not review_media.notification_is_genuine(
            raw, request.headers.get("X-Cld-Timestamp"), request.headers.get("X-Cld-Signature")):
        return api_error("Invalid signature", "UNAUTHORIZED", 401)
    review_media.handle_notification(review_media.parse_notification(raw))
    return jsonify({"success": True})
