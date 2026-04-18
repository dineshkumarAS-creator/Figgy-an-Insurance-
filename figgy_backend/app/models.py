import os
import logging
from enum import Enum
from datetime import datetime

from flask import current_app
from pymongo import MongoClient

# Logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("FIGGY_APP")

# ---------------------------------------------------------------------------
# Memory Storage (Hackathon Mode)
# ---------------------------------------------------------------------------

memory_workers = [
    {
        "worker_id": "GS-OVVSRL",
        "swiggy_id": "SWIG-1234",
        "phone": "9999999999",
        "tier": "Smart",
        "policy_status": "active",
        "zone": "North",
        "avg_daily_earnings": 600
    }
]

memory_claims = []

<<<<<<< HEAD
# ✅ NEW: Wallet Storage
memory_wallets = [
    {
        "worker_id": "GS-OVVSRL",
        "balance": 198,
        "transactions": [
            {
                "amount": 198,
                "type": "credit",
                "desc": "Claim payout",
                "date": "02 Apr 2025"
            }
        ]
    }
]
=======
# ---------------------------------------------------------------------------
# Ride payout ledger (completed deliveries, IST calendar date)
# ---------------------------------------------------------------------------
memory_ride_payouts: list[dict] = []

# ---------------------------------------------------------------------------
# Claim Document Schema
# All fields with types as comments — use as a template for new claim dicts.
# ---------------------------------------------------------------------------
CLAIM_SCHEMA_TEMPLATE = {
    # ── Identity ──────────────────────────────────────────────────────────
    "claim_id":             "",    # str  — "FIG-" + 4 random digits, e.g. FIG-8821
    "worker_id":            "",    # str  — GS-XXXXXX (from worker registration)
    "claim_source":         "",    # str  — "auto" | "manual"
    "tier":                 "",    # str  — worker's plan tier at time of claim

    # ── Claim Type & Window ───────────────────────────────────────────────
    "claim_type":           "",    # str  — "auto" | "manual" (Matches checklist)
    "disruption_type":      "",    # str  — "Heavy Rain" | "Extreme Heat" | "High AQI"
    "zone":                 "",    # str  — worker's registered delivery zone
    "start_time":           "",    # str  — ISO 8601 or "HH:MM" — disruption start
    "end_time":             "",    # str  — ISO 8601 or "HH:MM" — disruption end
    "time_window_hours":    0.0,   # float — total duration of disruption

    # ── Environmental Trigger Data (auto claims only) ─────────────────────
    "rain_mm_hr":           0.0,   # float — mm/hr at time of trigger
    "temp_c":               0.0,   # float — °C at time of trigger
    "aqi":                  0,     # int   — Air Quality Index at trigger time

    # ── Financial ─────────────────────────────────────────────────────────
    "estimated_loss":       0,     # int   — INR, self-reported or system estimate
    "actual_earnings":      0,     # int   — INR, real earnings during disruption period
    "income_loss":          0,     # int   — INR, validated loss after PoW check
    "eligible_payout":      0,     # int   — INR, min(income_loss * 0.66, tier_max)
    "tier_max_payout":      0,     # int   — INR, derived from worker's plan tier

    # ── Proof / Manual Submission ─────────────────────────────────────────
    "description":          "",    # str   — free-text disruption description
    "proof_urls":           [],    # list[str] — uploaded photo/doc URLs

    # ── Fraud & Verification ──────────────────────────────────────────────
    "fraud_risk":           "",    # str   — "low" | "medium" | "high"
    "fraud_flags":          [],    # list[str] — individual rule violations fired
    "pow_gps_ok":           None,  # bool  — GPS movement within expected range
    "pow_delivery_ok":      None,  # bool  — delivery count plausible for window

    # ── Status Lifecycle ──────────────────────────────────────────────────
    # under_review → verifying → approved | rejected | manual_review
    "status":               "",    # str   — current lifecycle stage
    "rejection_reason":     "",    # str   — populated only when status == "rejected"

    # ── Payout ────────────────────────────────────────────────────────────
    "payout_upi":           "",    # str   — UPI handle (from worker document)
    "payout_status":        "",    # str   — "pending" | "initiated" | "credited" | "failed"
    "razorpay_payout_id":   "",    # str   — returned by Razorpay Payout API
    "retry_eligible":       False, # bool  — if true, payout can be retried
    "last_upi_attempted":   "",    # str   — last UPI ID used for payout attempt

    # ── Timestamps ────────────────────────────────────────────────────────
    "created_at":           "",    # str   — ISO 8601 UTC
    "updated_at":           "",    # str   — ISO 8601 UTC
    "resolved_at":          "",    # str   — ISO 8601 UTC when status is final
}
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d

# ---------------------------------------------------------------------------
# Claim Status Enum
# ---------------------------------------------------------------------------
class ClaimStatus(str, Enum):
    UNDER_REVIEW   = "under_review"
    VERIFYING      = "verifying"
    APPROVED       = "approved"
    REJECTED       = "rejected"
    MANUAL_REVIEW  = "manual_review"
    PAID           = "paid"
    PAYMENT_FAILED = "payment_failed"
    ESCALATED      = "escalated"


# ---------------------------------------------------------------------------
# Database Handler
# ---------------------------------------------------------------------------
class Database:
    def __init__(self):
        self._client = None
        self.local_uri = os.getenv("MONGO_URI_LOCAL", "mongodb://localhost:27017/figgy")
        self.atlas_uri = os.getenv("MONGO_URI_ATLAS")
        self.db_name = os.getenv("DB_NAME", "figgy")

    @property
    def is_db_enabled(self):
        return current_app.config.get('USE_DB', False)

    def connect(self):
        if not self.is_db_enabled:
            logger.info("Using Memory Mode")
            return False

        try:
            self._client = MongoClient(self.local_uri, serverSelectionTimeoutMS=2000)
            self._client.server_info()
            logger.info("Connected to MongoDB")
            return True
        except Exception as e:
            logger.error(f"MongoDB failed: {e}")
            return False

    # -----------------------------------------------------------------------
    # Worker Methods
    # -----------------------------------------------------------------------
    def insert_worker(self, worker_doc: dict):
        if self.is_db_enabled and (self._client or self.connect()):
            try:
                self._client[self.db_name].workers.insert_one(worker_doc)
                return True
            except Exception as e:
                logger.error(f"DB Error: {e}")

        memory_workers.append(worker_doc)
        return True

    def get_all_workers(self):
        if self.is_db_enabled and (self._client or self.connect()):
            try:
                return list(self._client[self.db_name].workers.find({}, {"_id": 0}))
            except Exception as e:
                logger.error(f"DB Error: {e}")

        return memory_workers

    def get_worker(self, worker_id: str):
        if self.is_db_enabled and (self._client or self.connect()):
            try:
                return self._client[self.db_name].workers.find_one(
                    {"worker_id": worker_id}, {"_id": 0}
                )
            except Exception as e:
                logger.error(f"DB Error: {e}")

        for w in memory_workers:
            if w.get("worker_id") == worker_id:
                return w
        return None

    # -----------------------------------------------------------------------
    # ✅ WALLET METHODS
    # -----------------------------------------------------------------------

    def get_wallet(self, worker_id: str):
        # DB
        if self.is_db_enabled and (self._client or self.connect()):
            try:
                wallet = self._client[self.db_name].wallets.find_one(
                    {"worker_id": worker_id}, {"_id": 0}
                )
<<<<<<< HEAD
                if wallet:
                    return wallet
=======
                if result.modified_count > 0:
                    logger.info(f"Claim '{claim_id}' updated to '{status}' in MongoDB.")
                    self._notify_claim_state_change(claim_id, status)
                    return True
                else:
                    logger.warning(f"Claim '{claim_id}' not found in MongoDB for update.")
                    return False
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
            except Exception as e:
                logger.error(f"DB Error: {e}")

<<<<<<< HEAD
        # Memory
        for w in memory_wallets:
            if w["worker_id"] == worker_id:
                return w
=======
        # Memory Fallback — find and mutate in place
        for c in memory_claims:
            if c.get("claim_id") == claim_id:
                c.update(update_payload)
                logger.info(f"Claim '{claim_id}' updated to '{status}' in Memory.")
                self._notify_claim_state_change(claim_id, status)
                return True
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d

        # Create new wallet
        new_wallet = {
            "worker_id": worker_id,
            "balance": 0,
            "transactions": []
        }
        memory_wallets.append(new_wallet)
        return new_wallet

    def credit_wallet(self, worker_id: str, amount: float):
        wallet = self.get_wallet(worker_id)

        wallet["balance"] += amount
        wallet["transactions"].append({
            "amount": amount,
            "type": "credit",
            "desc": "Claim payout",
            "date": datetime.now().strftime("%d %b %Y")
        })

        if self.is_db_enabled and (self._client or self.connect()):
            try:
                self._client[self.db_name].wallets.update_one(
                    {"worker_id": worker_id},
                    {"$set": wallet},
                    upsert=True
                )
            except Exception as e:
                logger.error(f"DB Error: {e}")

        return wallet

    def withdraw_wallet(self, worker_id: str, amount: float):
        wallet = self.get_wallet(worker_id)

        if wallet["balance"] < amount:
            return {"error": "Insufficient balance"}

        wallet["balance"] -= amount
        wallet["transactions"].append({
            "amount": amount,
            "type": "debit",
            "desc": "Withdrawal",
            "date": datetime.now().strftime("%d %b %Y")
        })

        if self.is_db_enabled and (self._client or self.connect()):
            try:
                self._client[self.db_name].wallets.update_one(
                    {"worker_id": worker_id},
                    {"$set": wallet},
                    upsert=True
                )
            except Exception as e:
                logger.error(f"DB Error: {e}")

        return wallet

<<<<<<< HEAD
=======
    # -----------------------------------------------------------------------
    # Ride payouts — sum per worker per IST day (earnings_forecast)
    # -----------------------------------------------------------------------

    def insert_ride_payout(self, worker_id: str, amount_inr: int, ist_date: str) -> bool:
        """Append one completed ride payout for an IST calendar day (YYYY-MM-DD)."""
        doc = {
            "worker_id": worker_id,
            "amount_inr": int(amount_inr),
            "ist_date": ist_date,
            "completed_at": datetime.utcnow().isoformat() + "Z",
        }
        if self.is_db_enabled and (self._client or self.connect()):
            try:
                self.client[self.db_name].ride_payouts.insert_one(doc)
                doc.pop("_id", None)
                return True
            except Exception as e:
                logger.error(f"DB ride_payout insert error: {e}. Falling back to memory.")
        memory_ride_payouts.append(doc)
        return True

    def sum_ride_payouts_ist_day(self, worker_id: str, ist_date: str) -> tuple[int, int]:
        """Return (total_inr, ride_count) for worker on the given IST date."""
        total = 0
        count = 0
        if self.is_db_enabled and (self._client or self.connect()):
            try:
                cur = self.client[self.db_name].ride_payouts.find(
                    {"worker_id": worker_id, "ist_date": ist_date},
                    {"_id": 0},
                )
                for row in cur:
                    total += int(row.get("amount_inr") or 0)
                    count += 1
                return total, count
            except Exception as e:
                logger.error(f"DB sum_ride_payouts_ist_day error: {e}")
        for r in memory_ride_payouts:
            if r.get("worker_id") == worker_id and r.get("ist_date") == ist_date:
                total += int(r.get("amount_inr") or 0)
                count += 1
        return total, count

    def _notify_claim_state_change(self, claim_id: str, new_status: str) -> None:
        try:
            from app.utils.fcm_sync import push_earnings_forecast_refresh

            doc = self.get_claim(claim_id)
            if not doc:
                return
            wid = doc.get("worker_id")
            if wid:
                push_earnings_forecast_refresh(str(wid), str(claim_id), str(new_status))
        except Exception as exc:
            logger.debug("claim status → FCM hook skipped: %s", exc)

    @property
    def client(self):
        if self._client is None and self.is_db_enabled:
            self.connect()
        return self._client
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d

# Singleton
db_handler = Database()


# ---------------------------------------------------------------------------
# Policy Terms Store
# ---------------------------------------------------------------------------
class PolicyTermsStore:
    def __init__(self):
        self._terms = [
            {
                "version": "1.0",
                "language": "English",
                "content": "GigShield is a parametric micro-insurance product."
            }
        ]

    def get_terms(self):
        return self._terms[0]


terms_store = PolicyTermsStore()