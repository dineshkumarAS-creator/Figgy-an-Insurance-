from flask import Flask, jsonify
from flask_cors import CORS

from app.routes.worker import worker_bp
from app.routes.profile import profile_bp
from app.routes.wallet import wallet_bp
from app.routes.policy import policy_bp

def create_app():
    app = Flask(__name__)
    
    CORS(app)
    app.config.from_object('config.Config')

    app.register_blueprint(worker_bp)
    app.register_blueprint(profile_bp)
    app.register_blueprint(wallet_bp)
    app.register_blueprint(policy_bp)

    @app.route('/health', methods=['GET'])
    def health():
        return jsonify({"status": "ok"}), 200

    return app
