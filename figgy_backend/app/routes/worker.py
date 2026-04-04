import random
import string
import os
from datetime import datetime

from flask import Blueprint, request, jsonify

from app.utils.mock_generator import generate_worker_data
from app.utils.premium import calculate_premium as premium_calc
from app.models import db_handler

import joblib

# Load ML model (optional)
PREMIUM_MODEL = None
_model_path = os.path.join(os.path.dirname(__file__), "..", "..", "models", "premium_model.pkl")

try:
    if os.path.exists(_model_path):
        PREMIUM_MODEL = joblib.load(_model_path)
        print("[worker] Premium ML model loaded.")
    else:
        print("[worker] No ML model found, using rule-based.")
except Exception as e:
    print(f"[worker] Model load error: {e}")

# Blueprint
worker_bp = Blueprint('worker', __name__, url_prefix='/api/worker')


def generate_worker_id():
    chars = string.ascii_uppercase + string.digits
    return "GS-" + ''.join(random.choices(chars, k=6))


# ================= FETCH =================
@worker_bp.route('/fetch', methods=['POST'])
def fetch_worker():
    try:
        data = request.get_json() or {}
        identifier = data.get("swiggy_id") or data.get("phone")

        if not identifier:
            return jsonify({"status": "error", "message": "ID required"}), 400

        worker = generate_worker_data(identifier)

        if worker is None:
            workers = db_handler.get_all_workers()
            worker = next((w for w in workers if w.get("swiggy_id") == identifier or w.get("phone") == identifier), None)

        if worker is None:
            return jsonify({"status": "error", "message": "Worker not found"}), 404

        return jsonify({"status": "success", "data": worker}), 200

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


# ================= PREMIUM =================
@worker_bp.route('/premium/calculate', methods=['POST'])
def calculate_worker_premium():
    try:
        data = request.get_json() or {}

        premium = premium_calc(data)

        return jsonify({
            "status": "success",
            "premium": premium
        }), 200

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


# ================= REGISTER =================
@worker_bp.route('/register', methods=['POST'])
def register_worker():
    try:
        data = request.get_json() or {}

        identifier = data.get("swiggy_id") or data.get("phone")
        if not identifier:
            return jsonify({"status": "error", "message": "Identifier required"}), 400

        worker_id = generate_worker_id()

        premium_data = premium_calc(data)
        mock_data = generate_worker_data(identifier) or {}

        worker_doc = {
            **mock_data,
            **data,
            "worker_id": worker_id,
            "premium": premium_data,
            "created_at": datetime.utcnow().isoformat()
        }

        db_handler.insert_worker(worker_doc)

        return jsonify({
            "status": "success",
            "worker_id": worker_id,
            "premium": premium_data,
            "data": worker_doc
        }), 201

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


# ================= LIST =================
@worker_bp.route('/list', methods=['GET'])
def list_workers():
    try:
        workers = db_handler.get_all_workers()
        return jsonify({"status": "success", "data": workers}), 200
    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


# ================= UPDATE PROFILE =================
@worker_bp.route('/update_profile', methods=['POST'])
def update_profile():
    try:
        data = request.get_json() or {}
        worker_id = data.get("worker_id")

        if not worker_id:
            return jsonify({"status": "error", "message": "worker_id required"}), 400

        worker = db_handler.get_worker(worker_id)
        if not worker:
            return jsonify({"status": "error", "message": "Worker not found"}), 404

        worker.update(data)
        db_handler.update_worker(worker_id, worker)

        return jsonify({"status": "success", "data": worker}), 200

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


# ================= CANCEL POLICY =================
@worker_bp.route('/cancel_policy', methods=['POST'])
def cancel_policy():
    try:
        data = request.get_json() or {}
        identifier = data.get("worker_id") or data.get("swiggy_id") or data.get("phone")

        workers = db_handler.get_all_workers()
        worker = next((w for w in workers if w.get("worker_id") == identifier or w.get("phone") == identifier), None)

        if not worker:
            return jsonify({"status": "error", "message": "Worker not found"}), 404

        worker["policy_status"] = "cancelled"
        worker["cancelled_at"] = datetime.utcnow().isoformat()

        db_handler.update_worker(worker["worker_id"], worker)

        return jsonify({"status": "success", "data": worker}), 200

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500