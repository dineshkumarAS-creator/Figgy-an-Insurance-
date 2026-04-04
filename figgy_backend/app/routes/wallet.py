from flask import Blueprint, request, jsonify
import random

# Create Blueprint
wallet_bp = Blueprint('wallet', __name__)

# 🔹 Mock wallet data
wallet_data = {
    "balance": 500,
    "upi": "worker@upi",
    "transactions": [
        {
            "amount": 200,
            "reason": "Rain Compensation",
            "date": "Apr 2",
            "type": "payout"
        },
        {
            "amount": -50,
            "reason": "Premium Paid",
            "date": "Apr 1",
            "type": "premium"
        }
    ]
}

# 🔹 GET WALLET DATA (WITH FILTER SUPPORT)
@wallet_bp.route('/wallet/<user_id>', methods=['GET'])
def get_wallet(user_id):
    filter_type = request.args.get("type", "all")

    if filter_type == "all":
        filtered = wallet_data["transactions"]
    else:
        filtered = [
            t for t in wallet_data["transactions"]
            if t["type"] == filter_type
        ]

    return jsonify({
        "balance": wallet_data["balance"],
        "upi": wallet_data["upi"],
        "transactions": filtered
    })


# 🔹 WITHDRAW MONEY
@wallet_bp.route('/wallet/withdraw', methods=['POST'])
def withdraw():
    data = request.get_json()
    amount = data.get("amount", 0)

    if amount <= 0:
        return jsonify({"error": "Invalid amount"}), 400

    if amount > wallet_data["balance"]:
        return jsonify({"error": "Insufficient balance"}), 400

    wallet_data["balance"] -= amount

    wallet_data["transactions"].insert(0, {
        "amount": -amount,   # ✅ FIXED (negative)
        "reason": "Withdraw",
        "date": "Today",
        "type": "payout"
    })

    return jsonify({
        "message": "Withdraw successful",
        "balance": wallet_data["balance"]
    })


# 🔹 UPDATE UPI
@wallet_bp.route('/wallet/update-upi', methods=['POST'])
def update_upi():
    data = request.get_json()
    new_upi = data.get("upi")

    if not new_upi:
        return jsonify({"error": "UPI required"}), 400

    wallet_data["upi"] = new_upi

    return jsonify({
        "message": "UPI updated",
        "upi": wallet_data["upi"]
    })


# 🔥 AUTO CLAIM (SIMULATION)
@wallet_bp.route('/wallet/auto-claim', methods=['POST'])
def auto_claim():

    events = ["Heavy Rain", "Traffic Strike", "Accident Risk"]
    event = random.choice(events)

    payout = random.randint(100, 300)

    wallet_data["balance"] += payout

    wallet_data["transactions"].insert(0, {
        "amount": payout,
        "reason": event,
        "date": "Today",
        "type": "payout"
    })

    return jsonify({
        "message": "Claim processed",
        "event": event,
        "amount": payout,
        "balance": wallet_data["balance"]
    })