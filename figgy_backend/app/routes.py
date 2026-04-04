"""
figgy_backend/app/routes/claims.py
=====================================
POST /api/claims/auto-trigger   — Parametric auto-claim trigger
GET  /api/claims/<claim_id>     — Claim status lookup
"""

import logging
import uuid
from datetime import datetime, timezone

from flask import Blueprint, request, jsonify
from app.models import db_handler
from app.utils.weather_client import get_zone_conditions
from app.config.thresholds import evaluate_threshold, TRIGGER_THRESHOLDS

logger = logging.getLogger("FIGGY_CLAIMS_ROUTE")

claims_bp = Blueprint("claims", __name__, url_prefix="/api/claims")


# ---------------------------------------------------------------------------
# POST /api/claims/auto-trigger
# ---------------------------------------------------------------------------
@claims_bp.route("/auto-trigger", methods=["POST"])
def auto_trigger_claim():
    """
    Body: { "worker_id": "abc123", "zone": "North" }

    Returns:
    {
        "claim_id"       : "uuid",
        "status"         : "processing",
        "triggered_by"   : ["RAIN", "AQI"],   // whichever thresholds fired
        "worker_id"      : "abc123",
        "created_at"     : "ISO-8601"
    }

    Returns 400 if no threshold is breached (no disruption active).
    Returns 400 if worker_id is missing.
    """
    data      = request.get_json(force=True) or {}
    worker_id = data.get("worker_id", "").strip()
    zone      = data.get("zone", "North").strip().capitalize()

    if not worker_id:
        return jsonify({"error": "worker_id is required"}), 400

    # ── Check live weather thresholds ───────────────────────────────────────
    try:
        conditions = get_zone_conditions(zone)
    except Exception as exc:
        logger.error(f"[CLAIMS] Weather fetch failed: {exc}", exc_info=True)
        return jsonify({"error": "Unable to fetch zone weather"}), 500

    active_triggers = []
    for trigger_type, cfg in TRIGGER_THRESHOLDS.items():
        detected = conditions.get(cfg["field"])
        if evaluate_threshold(trigger_type, detected):
            active_triggers.append(trigger_type)

    if not active_triggers:
        return jsonify({
            "error":   "No active disruption. Payout triggers only if Rain > 40 mm/hr or AQI > 400.",
            "eligible": False,
        }), 400

    # ── Create claim record ─────────────────────────────────────────────────
    claim_id   = str(uuid.uuid4())
    created_at = datetime.now(timezone.utc).isoformat()

    claim_data = {
        "claim_id":      claim_id,
        "worker_id":     worker_id,
        "zone":          zone,
        "status":        "processing",
        "triggered_by":  active_triggers,
        "rain_mm_hr":    conditions.get("rain_mm_hr"),
        "aqi":           conditions.get("aqi"),
        "created_at":    created_at,
    }

    try:
        db_handler.create_claim(claim_data)
    except Exception as exc:
        logger.error(f"[CLAIMS] DB write failed: {exc}", exc_info=True)
        return jsonify({"error": "Failed to save claim"}), 500

    logger.info(f"[CLAIMS] Auto-claim created: {claim_id} | worker={worker_id} | triggers={active_triggers}")

    return jsonify({
        "claim_id":     claim_id,
        "status":       "processing",
        "triggered_by": active_triggers,
        "worker_id":    worker_id,
        "zone":         zone,
        "created_at":   created_at,
        "eligible":     True,
    }), 201


# ---------------------------------------------------------------------------
# GET /api/claims/<claim_id>
# ---------------------------------------------------------------------------
@claims_bp.route("/<claim_id>", methods=["GET"])
def get_claim_status(claim_id: str):
    try:
        claim = db_handler.get_claim(claim_id)
        if not claim:
            return jsonify({"error": "Claim not found"}), 404
        return jsonify(claim), 200
    except Exception as exc:
        logger.error(f"[CLAIMS] Fetch failed for {claim_id}: {exc}", exc_info=True)
        return jsonify({"error": "Failed to fetch claim"}), 500