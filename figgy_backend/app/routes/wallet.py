from flask import Blueprint, request, jsonify
import random

# Create Blueprint
wallet_bp = Blueprint('wallet', __name__)

# 🔹 Mock wallet data (shared across APIs)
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
            "amount": 50,
            "reason": "Premium Paid",
            "date": "Apr 1",
            "type": "premium"
        }
    ]
}

# 🔹 GET WALLET DATA
@wallet_bp.route('/wallet/<user_id>', methods=['GET'])
def get_wallet(user_id):
    return jsonify(wallet_data)


# 🔹 WITHDRAW MONEY
@wallet_bp.route('/wallet/withdraw', methods=['POST'])
def withdraw():
    data = request.get_json()
    amount = data.get("amount", 0)

    # Validation
    if amount <= 0:
        return jsonify({"error": "Invalid amount"}), 400

    if amount > wallet_data["balance"]:
        return jsonify({"error": "Insufficient balance"}), 400

    # Deduct balance
    wallet_data["balance"] -= amount

    # Add transaction
    wallet_data["transactions"].insert(0, {
        "amount": amount,
        "reason": "Withdraw",
        "date": "Today",
        "type": "payout"
    })

    return jsonify({
        "message": "Withdraw successful",
        "balance": wallet_data["balance"]
    })


# 🔥 AUTO CLAIM (ML SIMULATION)
@wallet_bp.route('/wallet/auto-claim', methods=['POST'])
def auto_claim():

    # Simulated real-world disruption events
    events = ["Heavy Rain", "Traffic Strike", "Accident Risk"]
    event = random.choice(events)

    # Simulated ML payout logic
    payout = random.randint(100, 300)

    # Add payout to wallet
    wallet_data["balance"] += payout

    # Add transaction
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