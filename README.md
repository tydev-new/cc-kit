# cc-kit

A small Claude Code kit for timed live-build interviews. Record the brief, build one useful slice, and show how you verified it.

| Start here | What it does |
|---|---|
| [Runbook](interview-runbook.md) | Set up, work the interview, and present the result. |
| [Setup](setup.sh) | Install the three project-local commands and their working agreement. |
| [10x commands](10x/commands/) | `/10x-req`, `/10x-build`, and `/10x-reset`. |
| [Sample cases](cases/) | Prior Auth, Returns, and Ledger Recon, with synthetic records. |

Install from the project folder.

macOS:

```bash
curl -fsSL https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- .
```

Linux:

```bash
wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- .
```

If you already have a checkout, `bash setup.sh /path/to/project` still works. Then open Claude Code in that project and follow the [runbook](interview-runbook.md).
