"""BSON/ObjectId and JWT helper utilities."""

import os
from datetime import datetime
from typing import Any, Dict, Iterable, List, Optional

import jwt
from bson import ObjectId
from flask import request


def parse_object_id(value: str) -> Optional[ObjectId]:
    """Safely convert a string to bson.ObjectId, returning None if invalid."""
    try:
        return ObjectId(value)
    except Exception:
        return None


def _convert_value(value: Any) -> Any:
    if isinstance(value, ObjectId):
        return str(value)
    if isinstance(value, datetime):
        return value.isoformat()
    if isinstance(value, list):
        return [_convert_value(item) for item in value]
    if isinstance(value, dict):
        return {k: _convert_value(v) for k, v in value.items()}
    return value


def serialize_doc(doc: Optional[Dict[str, Any]]) -> Optional[Dict[str, Any]]:
    """Serialize a MongoDB document into JSON-safe dict with string 'id'."""
    if doc is None:
        return None
    serialized: Dict[str, Any] = {}
    for key, value in doc.items():
        if key == "_id":
            serialized["id"] = str(value)
        elif key == "password_hash":
            continue
        else:
            serialized[key] = _convert_value(value)
    return serialized


def serialize_list(docs: Iterable[Dict[str, Any]]) -> List[Dict[str, Any]]:
    """Serialize an iterable of MongoDB documents."""
    return [item for doc in docs if (item := serialize_doc(doc)) is not None]


def get_request_user_id(payload: Optional[Dict[str, Any]] = None) -> Optional[str]:
    """Extract user_id from Bearer JWT if present, else query/payload 'user_id'."""
    auth_header = request.headers.get("Authorization", "")
    if auth_header.startswith("Bearer "):
        token = auth_header.split(" ", 1)[1].strip()
        secret = os.getenv("JWT_SECRET_KEY", "change-this-secret-key")
        try:
            decoded = jwt.decode(token, secret, algorithms=["HS256"])
            sub = decoded.get("sub")
            if sub:
                return str(sub)
        except Exception:
            pass

    if payload and payload.get("user_id"):
        return str(payload["user_id"])
    query_uid = request.args.get("user_id")
    return str(query_uid) if query_uid else None
