"""Flask application factory for the Smart Kisaan REST API."""

import os

from dotenv import load_dotenv
from flask import Flask
from flask_cors import CORS

from .routes import auth_bp, dashboard_bp, history_bp, notes_bp, reminders_bp


def create_app() -> Flask:
    env_path = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        ".env",
    )
    load_dotenv(env_path)

    app = Flask(__name__)
    CORS(app)

    app.register_blueprint(auth_bp)
    app.register_blueprint(history_bp)
    app.register_blueprint(notes_bp)
    app.register_blueprint(reminders_bp)
    app.register_blueprint(dashboard_bp)

    return app
