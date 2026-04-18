from datetime import datetime
from app.models import db_handler


# -------------------------------------------------------------------
# Get Wallet
# -------------------------------------------------------------------
def get_wallet(worker_id):
    return db_handler.get_wallet(worker_id)


# -------------------------------------------------------------------
# Credit Wallet (used when claim is approved)
# -------------------------------------------------------------------
def credit_wallet(worker_id, amount):
    return db_handler.credit_wallet(worker_id, amount)


# -------------------------------------------------------------------
# Withdraw Wallet
# -------------------------------------------------------------------
def withdraw_wallet(worker_id, amount):
    return db_handler.withdraw_wallet(worker_id, amount)


# -------------------------------------------------------------------
# Get Transaction History
# -------------------------------------------------------------------
def get_transaction_history(worker_id):
    wallet = db_handler.get_wallet(worker_id)
    return wallet.get("transactions", [])