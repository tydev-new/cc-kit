"""Small text helpers."""
from __future__ import annotations


def clean(text: str) -> str:
    return (text or "").strip()


def to_int(text: str):
    text = clean(text)
    return int(text) if text else None
