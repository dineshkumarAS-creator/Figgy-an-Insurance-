from flask import Blueprint, jsonify

profile_bp = Blueprint('profile', __name__)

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
        "wallet": {
            "balance": 198,
            "upi": "worker@upi"
        }
    })