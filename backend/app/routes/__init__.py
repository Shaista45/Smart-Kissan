from .auth_routes import auth_bp
from .dashboard_routes import dashboard_bp
from .history_routes import history_bp
from .notes_routes import notes_bp
from .reminders_routes import reminders_bp

__all__ = [
    "auth_bp",
    "dashboard_bp",
    "history_bp",
    "notes_bp",
    "reminders_bp",
]
