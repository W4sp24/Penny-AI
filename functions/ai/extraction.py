"""Turns the model's raw reply into the dict the Flutter app expects.

The output keys match ScanResult.fromMap in the app:
merchant, totalMinor (scan) or amountMinor (quick add), currency, date,
suggestedCategoryId, type, confidence.
"""
import json
import re
from datetime import datetime
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
from typing import Optional

from pydantic import ValidationError

from .schemas import CategoryRef, RawExtraction

SCAN = "scan"
QUICK_ADD = "quick_add"


def parse_model_json(text: str) -> Optional[dict]:
    """Reads the model's reply as JSON. Handles ```json fences. None if invalid."""
    if not text:
        return None
    cleaned = text.strip()
    cleaned = re.sub(r"^```(?:json)?\s*|\s*```$", "", cleaned)
    try:
        data = json.loads(cleaned)
    except json.JSONDecodeError:
        return None
    return data if isinstance(data, dict) else None


def to_minor(amount) -> Optional[int]:
    """Converts an amount to centavos using Decimal (never float math).
    Accepts numbers or text like "₱1,234.50". Returns None if not a positive amount."""
    if amount is None or isinstance(amount, bool):
        return None
    text = str(amount)
    text = re.sub(r"[^\d.\-]", "", text)  # drop currency symbols, commas, spaces
    try:
        value = Decimal(text)
    except InvalidOperation:
        return None
    if not value.is_finite() or value <= 0:
        return None
    return int((value * 100).quantize(Decimal(1), rounding=ROUND_HALF_UP))


def _valid_date(text: Optional[str]) -> Optional[str]:
    if not text:
        return None
    try:
        datetime.strptime(text, "%Y-%m-%d")
    except ValueError:
        return None
    return text


def _clamp(value: float) -> float:
    return max(0.0, min(1.0, float(value)))


def low_confidence_result(kind: str, base_currency: str) -> dict:
    """Fallback when nothing usable was read. The app sees total == null and
    switches to the manual form (FR-14)."""
    amount_key = "totalMinor" if kind == SCAN else "amountMinor"
    return {
        "merchant": None,
        amount_key: None,
        "currency": base_currency,
        "date": None,
        "suggestedCategoryId": None,
        "type": None,
        "confidence": 0.0,
    }


def build_result(
    raw: Optional[dict],
    categories: list,
    base_currency: str,
    kind: str,
) -> dict:
    """Validates the raw model output and returns the dict sent to the app.

    categories: list of {"id", "name"} dicts from the app.
    kind: SCAN or QUICK_ADD.
    """
    if raw is None:
        return low_confidence_result(kind, base_currency)

    try:
        extracted = RawExtraction.model_validate(raw)
    except ValidationError:
        return low_confidence_result(kind, base_currency)

    minor = to_minor(extracted.total)
    if minor is None:
        return low_confidence_result(kind, base_currency)

    # Only accept a category id the app actually has.
    valid_ids = {CategoryRef.model_validate(c).id for c in categories}
    category_id = extracted.category_id if extracted.category_id in valid_ids else None

    # Only quick add has a type.
    type_value = None
    if kind == QUICK_ADD and extracted.type in ("expense", "income"):
        type_value = extracted.type

    amount_key = "totalMinor" if kind == SCAN else "amountMinor"
    currency = (extracted.currency or base_currency).upper()
    merchant = extracted.merchant.strip() if extracted.merchant else None

    return {
        "merchant": merchant or None,
        amount_key: minor,
        "currency": currency,
        "date": _valid_date(extracted.date),
        "suggestedCategoryId": category_id,
        "type": type_value,
        "confidence": _clamp(extracted.confidence),
    }
