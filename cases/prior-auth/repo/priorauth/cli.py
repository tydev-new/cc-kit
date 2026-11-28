"""Command line entry point.

  python -m priorauth.cli decide REQUEST_ID     show one decision
  python -m priorauth.cli report                decision summary for all requests
"""
from __future__ import annotations

import argparse
import sys
from datetime import date

from . import config
from .engine import Engine
from .loaders.members import load_members
from .loaders.policy import load_policy
from .loaders.providers import load_providers
from .loaders.requests import load_requests
from .reports.summary import summarize

AS_OF = date(2026, 3, 31)  # the records snapshot date


def build_engine(records_dir=None) -> "tuple[Engine, list]":
    d = records_dir or config.RECORDS_DIR
    members = load_members(d / config.MEMBERS_FILE)
    providers = load_providers(d / config.PROVIDERS_FILE)
    policy = load_policy(d / config.POLICY_FILE)
    requests = load_requests(d / config.REQUESTS_FILE)
    return Engine(members, providers, policy, as_of=AS_OF), requests


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(prog="priorauth")
    sub = parser.add_subparsers(dest="cmd", required=True)
    p_decide = sub.add_parser("decide", help="decide one request")
    p_decide.add_argument("request_id")
    sub.add_parser("report", help="decision summary")
    args = parser.parse_args(argv)

    engine, requests = build_engine()
    if args.cmd == "decide":
        for r in requests:
            if r.request_id == args.request_id:
                d = engine.decide(r)
                print("%s: %s %s" % (d.request_id, d.outcome, ",".join(d.reasons)))
                return 0
        print("request not found: %s" % args.request_id, file=sys.stderr)
        return 1
    print(summarize(engine.decide_all(requests), requests))
    return 0


if __name__ == "__main__":
    sys.exit(main())
