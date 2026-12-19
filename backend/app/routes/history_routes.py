"""Scan history routes under /api/scans."""

from flask import Blueprint, jsonify, request
from pymongo import DESCENDING

from ..database import get_db
from ..models import build_scan_doc
from ..utils import serialize_doc, serialize_list
from ..utils.serializers import get_request_user_id

history_bp = Blueprint("history", __name__, url_prefix="/api/scans")


@history_bp.get("")
def get_scans():
    user_id = get_request_user_id()
    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    crop = request.args.get("crop", "").strip()
    query: dict = {"user_id": user_id}
    if crop and crop.lower() not in {"all", "all scans"}:
        query["crop_type"] = {"$regex": f"^{crop}$", "$options": "i"}

    try:
        db = get_db()
        cursor = db["scans"].find(query).sort("created_at", DESCENDING)
        return jsonify({"scans": serialize_list(cursor)}), 200
    except Exception as exc:
        return jsonify({"error": f"Failed to fetch scans: {exc}"}), 500


@history_bp.post("")
def create_scan():
    data = request.get_json(silent=True) or {}
    user_id = get_request_user_id(data)
    if not user_id:
        return jsonify({"error": "user_id is required"}), 400

    crop_type = str(data.get("crop_type", "Maize")).strip()
    predicted_disease = str(data.get("predicted_disease", "")).strip()
    if not predicted_disease:
        return jsonify({"error": "predicted_disease is required"}), 400

    doc = build_scan_doc(
        user_id=user_id,
        crop_type=crop_type,
        predicted_disease=predicted_disease,
        confidence_score=int(data.get("confidence_score", 90)),
        risk_level=str(data.get("risk_level", "MODERATE")),
        is_healthy=bool(data.get("is_healthy", False)),
        tags=data.get("tags"),
        date_label=data.get("date_label"),
    )

    try:
        db = get_db()
        result = db["scans"].insert_one(doc)
        doc["_id"] = result.inserted_id
        return jsonify({"scan": serialize_doc(doc)}), 201
    except Exception as exc:
        return jsonify({"error": f"Failed to save scan: {exc}"}), 500
