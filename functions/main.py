"""Cloud Functions entry points. Each function: check sign-in, validate the
input, count it against the daily limit, call the AI, validate the reply."""
from firebase_admin import firestore, initialize_app, storage
from firebase_functions import https_fn

from ai import extraction, prompts, provider, usage

initialize_app()

REGION = "asia-southeast1"  # must match EmulatorConfig.functionsRegion in the app
MAX_IMAGE_BYTES = 8 * 1024 * 1024


def _bad_request(message: str) -> https_fn.HttpsError:
    return https_fn.HttpsError(https_fn.FunctionsErrorCode.INVALID_ARGUMENT, message)


def _require_uid(req: https_fn.CallableRequest) -> str:
    if req.auth is None:
        raise https_fn.HttpsError(
            https_fn.FunctionsErrorCode.UNAUTHENTICATED, "Please sign in.")
    return req.auth.uid


def _require_categories(data: dict) -> list:
    categories = data.get("categories")
    if not isinstance(categories, list) or not categories:
        raise _bad_request("categories is required.")
    for c in categories:
        if not isinstance(c, dict) or "id" not in c or "name" not in c:
            raise _bad_request("Each category needs an id and a name.")
    return categories


@https_fn.on_call(region=REGION, secrets=["OPENROUTER_API_KEY"])
def scan_receipt(req: https_fn.CallableRequest) -> dict:
    uid = _require_uid(req)
    data = req.data or {}

    storage_path = data.get("storagePath")
    base_currency = data.get("baseCurrency")
    categories = _require_categories(data)
    if not isinstance(base_currency, str) or not base_currency:
        raise _bad_request("baseCurrency is required.")
    # Users may only scan their own uploads (matches storage.rules).
    if not isinstance(storage_path, str) or not storage_path.startswith(f"receipts/{uid}/"):
        raise _bad_request("Invalid receipt path.")

    usage.check_and_increment(
        firestore.client(), uid, usage.daily_limit(), usage.today_key())

    blob = storage.bucket().blob(storage_path)
    if not blob.exists():
        raise _bad_request("Receipt image not found.")
    image = blob.download_as_bytes()
    if len(image) > MAX_IMAGE_BYTES:
        raise _bad_request("Image is too large.")

    reply = provider.get_provider().complete(
        system_prompt=prompts.build_scan_prompt(categories, base_currency),
        user_text="Read this receipt.",
        image_bytes=image,
    )
    return extraction.build_result(
        extraction.parse_model_json(reply), categories, base_currency, extraction.SCAN)


@https_fn.on_call(region=REGION, secrets=["OPENROUTER_API_KEY"])
def parse_quick_add(req: https_fn.CallableRequest) -> dict:
    uid = _require_uid(req)
    data = req.data or {}

    text = data.get("text")
    base_currency = data.get("baseCurrency")
    today = data.get("today")
    categories = _require_categories(data)
    if not isinstance(text, str) or not text.strip():
        raise _bad_request("text is required.")
    if len(text) > 300:
        raise _bad_request("text is too long.")
    if not isinstance(base_currency, str) or not base_currency:
        raise _bad_request("baseCurrency is required.")
    if not isinstance(today, str) or not today:
        raise _bad_request("today is required.")

    usage.check_and_increment(
        firestore.client(), uid, usage.daily_limit(), usage.today_key())

    reply = provider.get_provider().complete(
        system_prompt=prompts.build_quick_add_prompt(categories, base_currency, today),
        user_text=text.strip(),
    )
    return extraction.build_result(
        extraction.parse_model_json(reply), categories, base_currency, extraction.QUICK_ADD)
