"""Farm notes routes under /api/notes."""

from datetime import datetime, timezone

from flask import Blueprint, jsonify, request
from pymongo import DESCENDING

from ..database import get_db
from ..models import build_note_doc
from ..utils import parse_object_id, serialize_doc, serialize_list
from ..utils.serializers import get_request_user_id

notes_bp = Blueprint("notes", __name__, url_prefix="/api/notes")


@notes_bp.get("")
def get_notes():
    user_id = get_request_user_id()
    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    try:
        db = get_db()
        cursor = db["farm_notes"].find({"user_id": user_id}).sort(
            "created_at", DESCENDING
        )
        return jsonify({"notes": serialize_list(cursor)}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to fetch notes: {exc}"}), 500


@notes_bp.post("")
def create_note():
    data = request.get_json(silent=True) or {}
    user_id = get_request_user_id(data)
    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    title = str(data.get("title", "")).strip() or "Field Observation"
    section = str(data.get("section", "Section A-2")).strip()
    body = str(data.get("body", "")).strip()

    doc = build_note_doc(
        user_id=user_id,
        title=title,
        section=section,
        body=body,
        tags=data.get("tags"),
        has_photo=bool(data.get("has_photo", False)),
        date_label=data.get("date"),
    )

    try:
        db = get_db()
        result = db["farm_notes"].insert_one(doc)
        doc["_id"] = result.inserted_id
        return jsonify({"note": serialize_doc(doc)}), 201
    except Exception as exc:
        return jsonify({"error": f"Failed to create note: {exc}"}), 500


@notes_bp.put("/<note_id>")
def update_note(note_id: str):
    oid = parse_object_id(note_id)
    if oid is None:
        return jsonify({"error": "Invalid note_id"}), 400

    data = request.get_json(silent=True) or {}
    updates: dict = {"updated_at": datetime.now(timezone.utc)}
    for field in ("title", "section", "body", "tags", "has_photo"):
        if field in data:
            updates[field] = data[field]

    try:
        db = get_db()
        updated = db["farm_notes"].find_one_and_update(
            {"_id": oid},
            {"$set": updates},
            return_document=True,
        )
        if updated is None:
            return jsonify({"error": "Note not found"}), 404
        return jsonify({"note": serialize_doc(updated)}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to update note: {exc}"}), 500


@notes_bp.delete("/<note_id>")
def delete_note(note_id: str):
    oid = parse_object_id(note_id)
    if oid is None:
        return jsonify({"error": "Invalid note_id"}), 400

    try:
        db = get_db()
        result = db["farm_notes"].delete_one({"_id": oid})
        if result.deleted_count == 0:
            return jsonify({"error": "Note not found"}), 404
        return jsonify({"deleted": True, "id": note_id}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to delete note: {exc}"}), 500
