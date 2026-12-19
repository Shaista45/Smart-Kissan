"""Reminders routes under /api/reminders."""

from datetime import datetime, timezone

from flask import Blueprint, jsonify, request
from pymongo import DESCENDING

from ..database import get_db
from ..models import build_reminder_doc
from ..utils import parse_object_id, serialize_doc, serialize_list
from ..utils.serializers import get_request_user_id

reminders_bp = Blueprint("reminders", __name__, url_prefix="/api/reminders")


@reminders_bp.get("")
def get_reminders():
    user_id = get_request_user_id()
    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    try:
        db = get_db()
        cursor = db["reminders"].find({"user_id": user_id}).sort(
            "created_at", DESCENDING
        )
        return jsonify({"reminders": serialize_list(cursor)}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to fetch reminders: {exc}"}), 500


@reminders_bp.post("")
def create_reminder():
    data = request.get_json(silent=True) or {}
    user_id = get_request_user_id(data)
    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    doc = build_reminder_doc(
        user_id=user_id,
        title=str(data.get("title", "")).strip() or "Scheduled Farm Task",
        subtitle=str(data.get("subtitle", "")).strip(),
        time=str(data.get("time", "08:30 AM")).strip(),
        day_group=str(data.get("day_group", "TODAY")),
        task_type=str(data.get("task_type", "General")),
        is_completed=bool(data.get("is_completed", False)),
    )

    try:
        db = get_db()
        result = db["reminders"].insert_one(doc)
        doc["_id"] = result.inserted_id
        return jsonify({"reminder": serialize_doc(doc)}), 201
    except Exception as exc:
        return jsonify({"error": f"Failed to create reminder: {exc}"}), 500


@reminders_bp.patch("/<reminder_id>/toggle")
def toggle_reminder(reminder_id: str):
    oid = parse_object_id(reminder_id)
    if oid is None:
        return jsonify({"error": "Invalid reminder_id"}), 400

    data = request.get_json(silent=True) or {}

    try:
        db = get_db()
        existing = db["reminders"].find_one({"_id": oid})
        if existing is None:
            return jsonify({"error": "Reminder not found"}), 404

        new_state = (
            bool(data["is_completed"])
            if "is_completed" in data
            else not bool(existing.get("is_completed", False))
        )

        updated = db["reminders"].find_one_and_update(
            {"_id": oid},
            {
                "$set": {
                    "is_completed": new_state,
                    "updated_at": datetime.now(timezone.utc),
                }
            },
            return_document=True,
        )
        return jsonify({"reminder": serialize_doc(updated)}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to toggle reminder: {exc}"}), 500


@reminders_bp.delete("/<reminder_id>")
def delete_reminder(reminder_id: str):
    oid = parse_object_id(reminder_id)
    if oid is None:
        return jsonify({"error": "Invalid reminder_id"}), 400

    try:
        db = get_db()
        result = db["reminders"].delete_one({"_id": oid})
        if result.deleted_count == 0:
            return jsonify({"error": "Reminder not found"}), 404
        return jsonify({"deleted": True, "id": reminder_id}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to delete reminder: {exc}"}), 500
