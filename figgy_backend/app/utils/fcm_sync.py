"""
Firebase Cloud Messaging — silent data push so the app can refresh earnings
without waiting for the next 5-minute poll when claim status changes.
"""

from __future__ import annotations

import logging
import os

import requests

from app.models import db_handler

logger = logging.getLogger("FCM_SYNC")

FCM_SERVER_KEY = os.getenv("FCM_SERVER_KEY", "")


def push_earnings_forecast_refresh(worker_id: str, claim_id: str, status: str) -> None:
    """
    Send a data-only FCM message. Flutter listens for action=refresh_earnings_forecast.
    """
    if not worker_id:
        return
    worker = db_handler.get_worker(worker_id)
    token = (worker or {}).get("fcm_token")
    if not token:
        logger.debug("[FCM] earnings refresh skipped — no fcm_token for %s", worker_id)
        return
    if not FCM_SERVER_KEY:
        logger.debug("[FCM] earnings refresh skipped — FCM_SERVER_KEY unset")
        return

    payload = {
        "to": token,
        "priority": "high",
        "data": {
            "type": "claim_state_change",
            "claim_id": str(claim_id),
            "status": str(status),
            "action": "refresh_earnings_forecast",
        },
    }
    try:
        r = requests.post(
            "https://fcm.googleapis.com/fcm/send",
            headers={
                "Authorization": f"key={FCM_SERVER_KEY}",
                "Content-Type": "application/json",
            },
            json=payload,
            timeout=5,
        )
        if r.status_code >= 300:
            logger.warning(
                "[FCM] earnings refresh push failed worker=%s status=%s body=%s",
                worker_id,
                r.status_code,
                r.text[:200],
            )
        else:
            logger.info("[FCM] earnings refresh push sent worker=%s claim=%s", worker_id, claim_id)
    except Exception as exc:
        logger.error("[FCM] earnings refresh push error worker=%s: %s", worker_id, exc)
