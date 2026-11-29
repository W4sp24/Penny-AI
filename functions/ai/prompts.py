"""Builds the system prompts from the text files in functions/prompts/."""
from pathlib import Path

_DIR = Path(__file__).resolve().parent.parent / "prompts"


def _category_lines(categories: list) -> str:
    return "\n".join(f'- {c["id"]}: {c["name"]}' for c in categories)


def build_scan_prompt(categories: list, base_currency: str) -> str:
    return (_DIR / "scan_receipt.txt").read_text(encoding="utf-8").format(
        categories=_category_lines(categories), base_currency=base_currency)


def build_quick_add_prompt(categories: list, base_currency: str, today: str) -> str:
    return (_DIR / "quick_add.txt").read_text(encoding="utf-8").format(
        categories=_category_lines(categories), base_currency=base_currency, today=today)
