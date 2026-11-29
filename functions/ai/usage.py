"""Daily AI usage limit (NFR-12). The counter lives at users/{uid}/aiUsage/{day}
and is written with the Admin SDK only; the Firestore rules block clients."""
import os
from datetime import datetime, timedelta, timezone

from firebase_admin import firestore
from firebase_functions import https_fn

# Philippines is UTC+8 with no daylight saving, so a fixed offset is enough
# (and avoids needing the tzdata package on Windows).
MANILA = timezone(timedelta(hours=8))


def daily_limit() -> int:
    """Reads AI_DAILY_LIMIT from functions/.env (default 30)."""
    return int(os.environ.get("AI_DAILY_LIMIT", "30"))


def today_key() -> str:
    """The document id for today, in Manila time, e.g. "2026-11-29"."""
    return datetime.now(MANILA).strftime("%Y-%m-%d")


def check_and_increment(db, uid: str, limit: int, day: str) -> int:
    """Adds one to today's count for this user.
    Raises RESOURCE_EXHAUSTED when the limit is already reached.
    Returns the new count."""
    ref = db.collection("users").document(uid).collection("aiUsage").document(day)

    @firestore.transactional
    def run(transaction):
        snapshot = ref.get(transaction=transaction)
        count = snapshot.get("count") if snapshot.exists else 0
        if count >= limit:
            raise https_fn.HttpsError(
                https_fn.FunctionsErrorCode.RESOURCE_EXHAUSTED,
                "Daily AI limit reached.",
            )
        transaction.set(ref, {"count": count + 1})
        return count + 1

    return run(db.transaction())
