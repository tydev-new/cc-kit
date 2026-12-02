# cc-kit

A small Claude Code kit for timed live-build interviews. Record the brief, build one useful slice, and show how you verified it.

| Start here | What it does |
|---|---|
| [Runbook](interview-runbook.md) | Set up, work the interview, and present the result. |
| [Setup](setup.sh) | Install the three project-local commands and their working agreement. |
| [10x commands](10x/commands/) | `/10x-req`, `/10x-build`, and `/10x-reset`. |
| [Sample cases](cases/) | Prior Auth, Returns, and Ledger Recon, with synthetic records. |

Install into a project:

```bash
git clone https://github.com/tydev-new/cc-kit.git
bash cc-kit/setup.sh /path/to/project
```

Then open Claude Code in that project and follow the [runbook](interview-runbook.md).
