"""
GET /api/radar/zones — live radar for delivery workers (zones, verdict, compass).
Auth: Bearer JWT (HS256) with claim sub or worker_id = worker_id query param.
"""

from __future__ import annotations

import jwt
from flask import Blueprint, current_app, jsonify, request

from app.models import db_handler
from app.utils.radar import (
    build_alerts,
    build_zone_snapshots,
    compass_arrow_zone_id,
    compute_verdict,
    finalize_zone_payloads,
    nearest_radar_zone_id,
)

radar_bp = Blueprint("radar", __name__, url_prefix="/api/radar")


def _decode_worker_jwt():
    """
    Returns (worker_id_str, None) on success, or (None, (jsonify_body, status_code)).
    """
    auth = request.headers.get("Authorization", "")
    if not auth.startswith("Bearer "):
        return None, (jsonify({"error": "missing_bearer_token"}), 401)

    token = auth[7:].strip()
    secret = current_app.config.get("WORKER_JWT_SECRET")
    if not secret:
        # Hackathon demo bypass: if no secret configured, accept worker_id from query
        return str(request.args.get("worker_id", "")), None

    try:
        payload = jwt.decode(token, secret, algorithms=["HS256"])
    except jwt.PyJWTError:
        return None, (jsonify({"error": "invalid_token"}), 401)

    sub = payload.get("sub") or payload.get("worker_id")
    if not sub:
        return None, (jsonify({"error": "token_missing_sub"}), 401)

    return str(sub), None


def _has_active_claim(worker_id: str) -> bool:
    """Non-terminal claim exists (client should poll every 30s)."""
    terminal = {"paid", "rejected"}
    for c in db_handler.get_claims_by_worker(worker_id):
        if c.get("status") not in terminal:
            return True
    return False


@radar_bp.route("/zones", methods=["GET"])
def radar_zones():
    token_worker, err = _decode_worker_jwt()
    if err is not None:
        return err

    worker_id = request.args.get("worker_id", "").strip()
    lat_raw = request.args.get("lat")
    lng_raw = request.args.get("lng")

    if not worker_id or lat_raw is None or lng_raw is None:
        return jsonify({"error": "worker_id, lat, and lng are required"}), 400

    if worker_id != token_worker:
        return jsonify({"error": "worker_id does not match token"}), 403

    try:
        lat = float(lat_raw)
        lng = float(lng_raw)
    except (TypeError, ValueError):
        return jsonify({"error": "lat and lng must be valid numbers"}), 400

    if not (-90 <= lat <= 90) or not (-180 <= lng <= 180):
        return jsonify({"error": "lat/lng out of range"}), 400

    zone_snapshots = build_zone_snapshots()
    worker_zone = nearest_radar_zone_id(lat, lng)
    verdict = compute_verdict(lat, lng, worker_zone, zone_snapshots)
    zones = finalize_zone_payloads(lat, lng, zone_snapshots)
    arrow = compass_arrow_zone_id(zones)

    poll_sec = 30 if _has_active_claim(worker_id) else 60

    body = {
        "worker_zone": worker_zone,
        "verdict": verdict,
        "zones": zones,
        "compass_arrow_to_zone": arrow,
        "poll_interval_sec": poll_sec,
    }
    return jsonify(body), 200


# ---------------------------------------------------------------------------
# GET /api/radar/alerts?worker_zone=<zone>&worker_id=<id>
# ---------------------------------------------------------------------------

_VALID_ZONES = {"A", "B", "C", "D", "North", "South", "East", "West", "Central"}


@radar_bp.route("/alerts", methods=["GET"])
def radar_alerts():
    """
    GET /api/radar/alerts?worker_zone=<zone_id>&worker_id=<id>

    Returns alert cards for the worker's zone, classified by severity.
    Client should poll every 60 seconds.

    Response shape
    --------------
    {
      "alerts": [
        {
          "id": str,
          "severity": "high" | "medium" | "low" | "watch",
          "title": str,          # plain language, no raw numbers
          "subtitle": str,       # plain language
          "type": str,           # RAIN|AQI|FLOOD|CURFEW|STRIKE|TRAFFIC
          "zone_ids_affected": [str, ...],
          "created_at": str      # ISO-8601 UTC
        }, ...
      ],
      "all_clear": bool,
      "poll_interval_sec": 60
    }

    Auth
    ----
    No Bearer JWT required — worker_id is validated only as a string
    (used for future audit logging). This keeps the Radar screen
    accessible before the user completes full KYC.
    """
    worker_zone = request.args.get("worker_zone", "").strip()
    worker_id   = request.args.get("worker_id",   "").strip()

    if not worker_zone:
        return jsonify({"error": "worker_zone is required"}), 400
    if not worker_id:
        return jsonify({"error": "worker_id is required"}), 400

    if worker_zone not in _VALID_ZONES:
        return jsonify({
            "error": f"Unknown worker_zone '{worker_zone}'",
            "valid_zones": sorted(_VALID_ZONES),
        }), 400

    try:
        payload = build_alerts(worker_zone)
    except Exception as exc:
        current_app.logger.error(
            f"[RADAR_ALERTS] Error building alerts for zone='{worker_zone}' "
            f"worker='{worker_id}': {exc}",
            exc_info=True,
        )
        return jsonify({"error": "Failed to build alerts"}), 500

    payload["poll_interval_sec"] = 60
    return jsonify(payload), 200


@radar_bp.route("/forecast", methods=["GET"])
def radar_forecast():
    """
    GET /api/radar/forecast?worker_id=<id>&hours=4&worker_zone=<zone_id>
    """
    worker_id   = request.args.get("worker_id", "").strip()
    worker_zone = request.args.get("worker_zone", "").strip()
    hours_raw   = request.args.get("hours", "4")

    if not worker_id:
        return jsonify({"error": "worker_id is required"}), 400
    if not worker_zone:
        return jsonify({"error": "worker_zone is required"}), 400

    try:
        hours = int(hours_raw)
    except ValueError:
        return jsonify({"error": "hours must be an integer"}), 400

    from app.utils.radar import build_radar_forecast
    try:
        forecast = build_radar_forecast(worker_id, worker_zone, hours)
        return jsonify(forecast), 200
    except Exception as exc:
        current_app.logger.error(f"[RADAR_FORECAST] Error: {exc}", exc_info=True)
        return jsonify({"error": "Failed to build forecast"}), 500
