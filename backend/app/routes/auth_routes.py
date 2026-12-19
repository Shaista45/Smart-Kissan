"""Authentication routes under /api/auth."""

from flask import Blueprint, jsonify, request

from ..services import AuthError, login_user, register_user, update_user_profile

auth_bp = Blueprint("auth", __name__, url_prefix="/api/auth")


@auth_bp.post("/register")
def register():
    data = request.get_json(silent=True) or {}
    try:
        user, token = register_user(
            full_name=str(data.get("full_name", "")),
            email=str(data.get("email", "")),
            password=str(data.get("password", "")),
            location=str(data.get("location", "Lahore, Pakistan")),
            primary_crops=data.get("primary_crops"),
            full_name_ur=data.get("full_name_ur"),
            location_ur=data.get("location_ur"),
        )
        return jsonify({"token": token, "user": user}), 201
    except AuthError as err:
        return jsonify({"error": err.message}), err.status_code
    except Exception as exc:
        return jsonify({"error": f"Registration failed: {exc}"}), 500


@auth_bp.post("/login")
def login():
    data = request.get_json(silent=True) or {}
    try:
        user, token = login_user(
            email=str(data.get("email", "")),
            password=str(data.get("password", "")),
        )
        return jsonify({"token": token, "user": user}), 200
    except AuthError as err:
        return jsonify({"error": err.message}), err.status_code
    except Exception as exc:
        return jsonify({"error": f"Login failed: {exc}"}), 500


@auth_bp.put("/profile/<user_id>")
def update_profile(user_id: str):
    data = request.get_json(silent=True) or {}
    try:
        user = update_user_profile(
            user_id=user_id,
            full_name=data.get("full_name"),
            email=data.get("email"),
            location=data.get("location"),
            primary_crops=data.get("primary_crops"),
            full_name_ur=data.get("full_name_ur"),
            location_ur=data.get("location_ur"),
        )
        return jsonify({"user": user}), 200
    except AuthError as err:
        return jsonify({"error": err.message}), err.status_code
    except Exception as exc:
        return jsonify({"error": f"Profile update failed: {exc}"}), 500
