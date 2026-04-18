from flask import Flask, jsonify
from flask_cors import CORS

# Routes
from app.routes.worker import worker_bp
from app.routes.terms import terms_bp
from app.routes.payment import payment_bp
from app.routes.payout import payout_bp
from app.routes.claims import claims_bp
from app.routes.weather import weather_bp
from app.routes.demo import demo_bp
from app.routes.admin import admin_bp
from app.routes.telemetry_routes import telemetry_bp
from app.routes.demand import demand_bp
<<<<<<< HEAD
from app.routes.profile import profile_bp
from app.routes.wallet import wallet_bp
from app.routes.policy import policy_bp

# Scheduler
from app.utils.scheduler import init_scheduler, scheduler

=======
from app.routes.radar import radar_bp
from app.utils.scheduler import init_scheduler
>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d

def create_app():
    app = Flask(__name__)

    # Load config
    app.config.from_object('config.Config')

    # Enable CORS (only once is enough)
    CORS(app, resources={r"/*": {"origins": "*"}})

    # Register Blueprints (ONLY ONCE each)
    app.register_blueprint(worker_bp)
    app.register_blueprint(terms_bp)
    app.register_blueprint(payment_bp)
    app.register_blueprint(payout_bp)
    app.register_blueprint(claims_bp)
    app.register_blueprint(weather_bp)
    app.register_blueprint(demo_bp)
    app.register_blueprint(telemetry_bp)
    app.register_blueprint(demand_bp)
<<<<<<< HEAD
    app.register_blueprint(profile_bp)
    app.register_blueprint(wallet_bp)
    app.register_blueprint(policy_bp)

    # Admin with prefix
=======
    app.register_blueprint(radar_bp)

>>>>>>> d61184ab2b7c6787afa4d2a22a3af451dc3e6b7d
    app.register_blueprint(admin_bp, url_prefix='/admin')

    # Ensure DB indexes
    with app.app_context():
        _ensure_claim_indexes(app)

    # Start scheduler
    init_scheduler(app)

    # Shutdown scheduler safely
    import atexit
    atexit.register(lambda: scheduler.shutdown())

    # Health check route
    @app.route('/health', methods=['GET'])
    def health():
        return jsonify({"status": "ok"}), 200

    return app


def _ensure_claim_indexes(app: Flask):
    """Create MongoDB indexes (safe + idempotent)."""
    from app.models import db_handler
    import logging

    logger = logging.getLogger("FIGGY_APP")

    if not app.config.get("USE_DB", False):
        return

    try:
        client = db_handler.client
        if client is None:
            return

        db = client[db_handler.db_name]

        # Indexes
        db.claims.create_index("claim_id", unique=True, background=True)
        db.claims.create_index("worker_id", background=True)

        logger.info("✅ MongoDB claim indexes ensured.")

    except Exception as e:
        logger.warning(f"⚠️ Could not create claim indexes: {e}")