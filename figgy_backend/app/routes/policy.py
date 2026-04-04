from flask import Blueprint, jsonify

policy_bp = Blueprint('policy', __name__)

@policy_bp.route('/policies/<user_id>', methods=['GET'])
def get_policies(user_id):
    return jsonify({
        "active": {
            "name": "Smart Saver Plan",
            "premium": 20,
            "claims": 2
        },
        "past": [
            {"name": "Basic Shield", "status": "Expired"}
        ]
    })