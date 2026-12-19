"""MongoDB singleton connection and index initialization."""

import os
from threading import Lock
from typing import Optional, Tuple

from pymongo import ASCENDING, DESCENDING, MongoClient
from pymongo.database import Database

_client: Optional[MongoClient] = None
_indexes_initialized: bool = False
_lock = Lock()


def get_client() -> MongoClient:
    """Return a singleton PyMongo client configured from environment variables."""
    global _client
    if _client is None:
        with _lock:
            if _client is None:
                mongo_uri = os.getenv(
                    "MONGO_URI",
                    "mongodb://localhost:27017/smart_kisaan",
                ).strip()
                _client = MongoClient(
                    mongo_uri,
                    serverSelectionTimeoutMS=5000,
                    connectTimeoutMS=5000,
                )
    return _client


def get_db() -> Database:
    """Return the configured MongoDB database instance and ensure indexes exist."""
    global _indexes_initialized
    client = get_client()
    db_name = os.getenv("DB_NAME", "smart_kisaan").strip() or "smart_kisaan"
    db = client[db_name]

    if not _indexes_initialized:
        with _lock:
            if not _indexes_initialized:
                try:
                    db["users"].create_index(
                        [("email", ASCENDING)],
                        unique=True,
                        name="idx_users_email_unique",
                    )
                    db["scans"].create_index(
                        [("user_id", ASCENDING), ("created_at", DESCENDING)],
                        name="idx_scans_user_created",
                    )
                    db["farm_notes"].create_index(
                        [("user_id", ASCENDING), ("created_at", DESCENDING)],
                        name="idx_notes_user_created",
                    )
                    db["reminders"].create_index(
                        [("user_id", ASCENDING), ("created_at", DESCENDING)],
                        name="idx_reminders_user_created",
                    )
                    _indexes_initialized = True
                except Exception:
                    # Allow app startup when offline; indexes will be retried on next DB call.
                    pass

    return db


def check_db_health() -> Tuple[bool, str]:
    """Ping MongoDB admin command and return (is_connected, status_message)."""
    try:
        client = get_client()
        client.admin.command("ping")
        return True, "connected"
    except Exception as exc:
        return False, str(exc)
