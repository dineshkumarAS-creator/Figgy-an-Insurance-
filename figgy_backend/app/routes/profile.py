from flask import Blueprint, jsonify, request

profile_bp = Blueprint('profile', __name__)

# -------------------------------
# Dummy Data (Replace with DB later)
# -------------------------------

wallet_data = {
    "balance": 198,
    "upi": "worker@upi"
}

policies_data = {
    "active": {
        "name": "Smart Saver Plan",
        "premium": 20,
        "payout": 438,
        "claims": 2,
        "weeks": 13
    },
    "past": [
        {"name": "Basic Shield", "status": "Expired"}
    ]
}

# -------------------------------
# PROFILE API
# -------------------------------

@profile_bp.route('/profile/<user_id>', methods=['GET'])
def get_profile(user_id):
    return jsonify({
        "name": "Ravi Kumar",
        "location": "T Nagar",
        "incomeType": "Medium income",
        "stats": {
            "earnings": 520,
            "hours": 5,
            "deliveries": 12
        },
        "wallet": wallet_data,
        "activePlan": policies_data["active"]
    })

# -------------------------------
# WALLET APIs
# -------------------------------

@profile_bp.route('/wallet/<user_id>', methods=['GET'])
def get_wallet(user_id):
    return jsonify(wallet_data)


@profile_bp.route('/wallet/withdraw', methods=['POST'])
def withdraw_money():
    if wallet_data["balance"] <= 0:
        return jsonify({"error": "No balance available"}), 400

    wallet_data["balance"] = 0
    return jsonify({
        "message": "Withdrawal successful",
        "balance": wallet_data["balance"]
    })


@profile_bp.route('/wallet/update-upi', methods=['POST'])
def update_upi():
    data = request.get_json()

    if not data or "upi" not in data:
        return jsonify({"error": "UPI ID required"}), 400

    wallet_data["upi"] = data["upi"]

    return jsonify({
        "message": "UPI updated successfully",
        "upi": wallet_data["upi"]
    })

# -------------------------------
# POLICIES APIs
# -------------------------------

@profile_bp.route('/policies/<user_id>', methods=['GET'])
def get_policies(user_id):
    return jsonify(policies_data)

# -------------------------------
# CANCEL POLICY
# -------------------------------

@profile_bp.route('/cancel-policy', methods=['POST'])
def cancel_policy():
    data = request.get_json()

    if not data or "reason" not in data:
        return jsonify({"error": "Cancellation reason required"}), 400

    if policies_data["active"] is None:
        return jsonify({"error": "No active policy"}), 400

    reason = data["reason"]

    policies_data["active"] = None

    return jsonify({
        "message": "Policy cancelled successfully",
        "reason": reason
    })