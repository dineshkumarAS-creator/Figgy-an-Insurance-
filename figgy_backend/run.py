import atexit
import logging
import os

from apscheduler.schedulers.background import BackgroundScheduler
from flask import Flask

from app import create_app
from app.models import db_handler
from app.utils.weather import WeatherService

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("FIGGY_RUN")

# ---------------------------------------------------------------------------
# Create Flask App
# ---------------------------------------------------------------------------
app: Flask = create_app()

# ---------------------------------------------------------------------------
# SIMPLE WEATHER TRIGGER (clean version)
# ---------------------------------------------------------------------------
def check_weather_and_trigger():
    with app.app_context():
        zones = ["North", "South", "East", "West", "Central"]
        svc = WeatherService()

        logger.info("Checking weather...")

        for zone in zones:
            weather = svc.get_zone_weather(zone)

            if not weather.get("disruption_triggered"):
                continue

            workers = db_handler.get_all_workers()

            for worker in workers:
                if worker.get("zone") != zone:
                    continue

                worker_id = worker.get("worker_id")
                amount = 200  # fixed payout for now

                # 💥 CREDIT WALLET HERE
                db_handler.credit_wallet(worker_id, amount)

                logger.info(f"Wallet credited ₹{amount} → {worker_id}")

# ---------------------------------------------------------------------------
# Scheduler
# ---------------------------------------------------------------------------
def start_scheduler():
    scheduler = BackgroundScheduler()
    scheduler.add_job(
        func=check_weather_and_trigger,
        trigger="interval",
        minutes=15,
        id="weather_job",
        replace_existing=True
    )
    scheduler.start()

    atexit.register(lambda: scheduler.shutdown())
    logger.info("Scheduler started")

# ---------------------------------------------------------------------------
# MAIN
# ---------------------------------------------------------------------------
if __name__ == "__main__":
    host = os.getenv("HOST", "0.0.0.0")
    port = int(os.getenv("PORT", 5000))
    debug = True

    # Start scheduler
    start_scheduler()

    logger.info(f"Starting Flask on {host}:{port}")
    app.run(host=host, port=port, debug=debug, use_reloader=False)