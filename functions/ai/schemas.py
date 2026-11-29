"""Shapes of the data going through the AI pipeline."""
from typing import Any, Optional

from pydantic import BaseModel, Field


class RawExtraction(BaseModel):
    """What we ask the model to return. Every field is optional because the
    model may not find it; extraction.py decides what is usable."""

    merchant: Optional[str] = None
    total: Optional[Any] = None  # number or text like "₱1,234.50"
    currency: Optional[str] = None
    date: Optional[str] = None  # "yyyy-MM-dd"
    category_id: Optional[str] = None
    type: Optional[str] = None  # "expense" or "income" (quick add only)
    confidence: float = Field(default=0.0)


class CategoryRef(BaseModel):
    """The id + name pair the app sends for each category."""

    id: str
    name: str
