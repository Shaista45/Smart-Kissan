"""Authentication and profile business logic backed by MongoDB."""

import os
from datetime import datetime, timedelta, timezone
from typing import Any, Dict, List, Optional, Tuple

import jwt
from pymongo.errors import DuplicateKeyError
from werkzeug.security import check_password_hash, generate_password_hash

from ..database import get_db
from ..models import build_user_doc, resolve_location_ur
from ..utils import parse_object_id, serialize_doc


class AuthError(Exception):
    """Domain error with an HTTP status code for auth operations."""

    def __init__(self, message: str, status_code: int = 400) -> None:
        super().__init__(message)
        self.message = message
        self.status_code = status_code


def _create_jwt(user_id: str, email: str) -> str:
    secret = os.getenv("JWT_SECRET_KEY", "change-this-secret-key")
    now = datetime.now(timezone.utc)
    payload = {
        "sub": user_id,
        "email": email,
        "iat": now,
        "exp": now + timedelta(days=30),
    }
    return jwt.encode(payload, secret, algorithm="HS256")


def _ensure_urdu_user_fields(user: Dict[str, Any]) -> Dict[str, Any]:
    user.setdefault("full_name_ur", "")
    if not user.get("location_ur"):
        user["location_ur"] = resolve_location_ur(
            str(user.get("location", "Lahore, Pakistan"))
        )
    return user


def register_user(
    full_name: str,
    email: str,
    password: str,
    location: str = "Lahore, Pakistan",
    primary_crops: Optional[List[str]] = None,
    full_name_ur: Optional[str] = None,
    location_ur: Optional[str] = None,
) -> Tuple[Dict[str, Any], str]:
    normalized_email = email.strip().lower()
    if not full_name.strip() or not normalized_email or not password:
        raise AuthError("full_name, email, and password are required.", 400)

    db = get_db()
    if db["users"].find_one({"email": normalized_email}):
        raise AuthError("An account with this email already exists.", 409)

    password_hash = generate_password_hash(password)
    doc = build_user_doc(
        full_name=full_name,
        email=normalized_email,
        password_hash=password_hash,
        location=location,
        primary_crops=primary_crops,
        full_name_ur=full_name_ur,
        location_ur=location_ur,
    )

    try:
        result = db["users"].insert_one(doc)
    except DuplicateKeyError as exc:
        raise AuthError("An account with this email already exists.", 409) from exc

    doc["_id"] = result.inserted_id
    user = serialize_doc(doc)
    assert user is not None
    _ensure_urdu_user_fields(user)
    token = _create_jwt(user["id"], user["email"])
    return user, token


def login_user(email: str, password: str) -> Tuple[Dict[str, Any], str]:
    normalized_email = email.strip().lower()
    if not normalized_email or not password:
        raise AuthError("email and password are required.", 400)

    db = get_db()
    doc = db["users"].find_one({"email": normalized_email})
    if not doc or not check_password_hash(doc.get("password_hash", ""), password):
        raise AuthError("Invalid email or password.", 401)

    user = serialize_doc(doc)
    assert user is not None
    _ensure_urdu_user_fields(user)
    token = _create_jwt(user["id"], user["email"])
    return user, token


def update_user_profile(
    user_id: str,
    full_name: Optional[str] = None,
    email: Optional[str] = None,
    location: Optional[str] = None,
    primary_crops: Optional[List[str]] = None,
    full_name_ur: Optional[str] = None,
    location_ur: Optional[str] = None,
) -> Dict[str, Any]:
    oid = parse_object_id(user_id)
    if oid is None:
        raise AuthError("Invalid user_id.", 400)

    updates: Dict[str, Any] = {"updated_at": datetime.now(timezone.utc)}
    if full_name is not None and full_name.strip():
        updates["full_name"] = full_name.strip()
    if full_name_ur is not None:
        updates["full_name_ur"] = full_name_ur.strip()
    if email is not None and email.strip():
        updates["email"] = email.strip().lower()
    if location is not None and location.strip():
        updates["location"] = location.strip()
        updates["location_ur"] = resolve_location_ur(location, location_ur)
    elif location_ur is not None and location_ur.strip():
        updates["location_ur"] = location_ur.strip()
    if primary_crops is not None:
        updates["primary_crops"] = primary_crops

    db = get_db()
    try:
        updated = db["users"].find_one_and_update(
            {"_id": oid},
            {"$set": updates},
            return_document=True,
        )
    except DuplicateKeyError as exc:
        raise AuthError("Email is already in use by another account.", 409) from exc

    if updated is None:
        raise AuthError("User not found.", 404)

    user = serialize_doc(updated)
    assert user is not None
    _ensure_urdu_user_fields(user)
    return user
