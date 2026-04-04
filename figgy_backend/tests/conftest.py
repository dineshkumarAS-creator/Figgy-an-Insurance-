"""Shared Flask app — one create_app() per test session (APScheduler singleton)."""

import os

import pytest

os.environ.setdefault("WORKER_JWT_SECRET", "test-secret-for-radar")


@pytest.fixture(scope="session")
def app():
    from app import create_app

    application = create_app()
    application.config["WORKER_JWT_SECRET"] = "test-secret-for-radar"
    return application


@pytest.fixture(scope="session")
def client(app):
    return app.test_client()
