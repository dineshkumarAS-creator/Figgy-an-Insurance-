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
                if wallet:
                    return wallet
            except Exception as e:
                logger.error(f"DB Error: {e}")

        # Memory
        for w in memory_wallets:
            if w["worker_id"] == worker_id:
                return w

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