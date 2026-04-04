from flask import Blueprint, jsonify
from app.routes.wallet import wallet_data  # Moved to top level if architecture allows, or handled via a store

policy_bp = Blueprint('policy', __name__)

# Mock policy data
policy_data = {
    "active": {
        "name": "Smart Saver Plan",
        "premium": 20,
        "claims": 2
    },
    "past": []
}

# 🔹 GET POLICIES
@policy_bp.route('/policies/<user_id>', methods=['GET'])
def get_policies(user_id):
    return jsonify(policy_data)


# 🔹 CANCEL POLICY
@policy_bp.route('/policies/cancel', methods=['POST'])
def cancel_policy():
    # Local import to prevent circular dependency with wallet.py
    # (Ideally, shared state should be moved to app.models.db_handler)
    from app.routes.wallet import wallet_data

    if not policy_data["active"]:
        return {"error": "No active plan"}, 400

    # Refund logic (example: partial refund)
    refund = 50

    # Add money to wallet
    wallet_data["balance"] += refund

    wallet_data["transactions"].insert(0, {
        "amount": refund,
        "reason": "Policy Refund",
        "date": "Today",
        "type": "payout"
    })

    # Move active → past
    policy_data["past"].append(policy_data["active"])
    policy_data["active"] = None

    return {
        "message": "Policy cancelled",
        "refund": refund
    }