"""Disease knowledge base and health check routes under /api."""

from flask import Blueprint, jsonify

from ..database import check_db_health, get_db
from ..models import SEED_DISEASES
from ..utils import serialize_list

dashboard_bp = Blueprint("dashboard", __name__, url_prefix="/api")


@dashboard_bp.get("/diseases")
def get_diseases():
    try:
        db = get_db()
        collection = db["diseases"]
        if collection.count_documents({}) == 0:
            collection.insert_many([dict(item) for item in SEED_DISEASES])
        else:
            for item in SEED_DISEASES:
                collection.update_one(
                    {"id": item["id"]},
                    {"$set": dict(item)},
                    upsert=True,
                )
        diseases = serialize_list(collection.find({}))
        return jsonify({"diseases": diseases}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to fetch diseases: {exc}"}), 500


@dashboard_bp.get("/health")
def health_check():
    ok, message = check_db_health()
    if ok:
        return jsonify({"status": "ok", "database": "connected"}), 200
    return (
        jsonify(
            {
                "status": "error",
                "database": "disconnected",
                "detail": message,
            }
        ),
        503,
    )
