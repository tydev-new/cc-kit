from datetime import date, datetime

import pytest

from priorauth.util.dates import age_on, parse_date, parse_timestamp


def test_parse_date_iso():
    assert parse_date("2026-02-03") == date(2026, 2, 3)


def test_parse_date_blank():
    assert parse_date("  ") is None


def test_parse_date_bad_raises():
    with pytest.raises(ValueError):
        parse_date("02/03/2026")


def test_parse_timestamp():
    assert parse_timestamp("2026-02-03T14:22:10Z") == datetime(2026, 2, 3, 14, 22, 10)


def test_age_on_birthday_boundary():
    assert age_on(date(2000, 3, 31), date(2026, 3, 30)) == 25
    assert age_on(date(2000, 3, 31), date(2026, 3, 31)) == 26
