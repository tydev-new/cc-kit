from pathlib import Path

from priorauth import cli

FIX = Path(__file__).parent / "fixtures"


def test_build_engine_and_decide():
    engine, requests = cli.build_engine(FIX)
    assert len(requests) == 3
    outcomes = [engine.decide(r).outcome for r in requests]
    assert outcomes == ["approved", "denied", "approved"]
