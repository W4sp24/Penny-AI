from ai.extraction import (
    QUICK_ADD,
    SCAN,
    build_result,
    parse_model_json,
    to_minor,
)

CATS = [{"id": "food_dining", "name": "Food & Dining"}, {"id": "other", "name": "Other"}]


def test_to_minor_handles_text_and_numbers():
    assert to_minor("486.50") == 48650
    assert to_minor("₱1,234.50") == 123450
    assert to_minor(180) == 18000
    assert to_minor(0.1 + 0.2) == 30  # no float drift


def test_to_minor_rejects_bad_amounts():
    assert to_minor(None) is None
    assert to_minor("abc") is None
    assert to_minor(0) is None
    assert to_minor(-5) is None


def test_parse_model_json_strips_fences():
    assert parse_model_json('```json\n{"total": 5}\n```') == {"total": 5}
    assert parse_model_json("not json") is None


def test_scan_result_uses_total_minor():
    raw = {"merchant": " Jollibee ", "total": "180.00", "currency": "php",
           "date": "2026-11-29", "category_id": "food_dining", "confidence": 0.9}
    out = build_result(raw, CATS, "PHP", SCAN)
    assert out["totalMinor"] == 18000
    assert out["currency"] == "PHP"
    assert out["merchant"] == "Jollibee"
    assert out["suggestedCategoryId"] == "food_dining"
    assert out["type"] is None
    assert "amountMinor" not in out


def test_quick_add_uses_amount_minor_and_type():
    raw = {"total": 180, "category_id": "food_dining", "type": "expense", "confidence": 0.8}
    out = build_result(raw, CATS, "PHP", QUICK_ADD)
    assert out["amountMinor"] == 18000
    assert out["type"] == "expense"
    assert out["currency"] == "PHP"  # falls back to base currency


def test_unknown_category_and_bad_date_become_null():
    raw = {"total": 50, "category_id": "made_up", "date": "29/11/2026", "confidence": 2}
    out = build_result(raw, CATS, "PHP", SCAN)
    assert out["suggestedCategoryId"] is None
    assert out["date"] is None
    assert out["confidence"] == 1.0  # clamped


def test_missing_total_gives_low_confidence_fallback():
    out = build_result({"merchant": "X", "confidence": 0.9}, CATS, "PHP", SCAN)
    assert out["totalMinor"] is None
    assert out["confidence"] == 0.0


def test_unparseable_reply_gives_fallback():
    out = build_result(None, CATS, "PHP", QUICK_ADD)
    assert out["amountMinor"] is None
    assert out["confidence"] == 0.0
