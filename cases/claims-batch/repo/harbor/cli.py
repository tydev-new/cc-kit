"""Command line entry point for the daytime claims tools."""
import argparse
import sys

from .adjudicate import adjudicate, find_claim
from .loader import load_claims, load_policies, policies_by_number
from .report import format_decision, summarize


def cmd_report(_args) -> int:
    claims, skipped = load_claims()
    print(summarize(claims, skipped))
    return 0


def cmd_adjudicate(args) -> int:
    claims, _skipped = load_claims()
    policies = policies_by_number(load_policies())
    claim = find_claim(claims, args.claim_id)
    if claim is None:
        print("claim not found or not loaded: %s" % args.claim_id, file=sys.stderr)
        return 1
    print(format_decision(adjudicate(claim, policies)))
    return 0


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(prog="harbor", description="Harbor Mutual claims desk tools")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("report", help="summarize the claims extract").set_defaults(func=cmd_report)
    adj = sub.add_parser("adjudicate", help="re-run the ported rules on one claim")
    adj.add_argument("claim_id")
    adj.set_defaults(func=cmd_adjudicate)
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
