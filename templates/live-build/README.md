# Live-build project template

Copy this into the customer project at the start of a practice or interview build. Setup does not do this for you.

From the project folder:

```bash
curl -sL https://github.com/tydev-new/cc-kit/archive/refs/heads/main.tar.gz | tar xz -C /tmp && bash /tmp/cc-kit-main/tools/10x.sh .
```

Linux:

```bash
wget -qO- https://github.com/tydev-new/cc-kit/archive/refs/heads/main.tar.gz | tar xz -C /tmp && bash /tmp/cc-kit-main/tools/10x.sh .
```

Or from the kit repo:

```bash
bash tools/10x.sh /path/to/project
```

That writes:

- `.claude/commands/`: the five slash commands `/10x-blockers`, `/10x-req`, `/10x-build`, `/10x-rebuild`, and `/10x-demo`
- `CLAUDE.md`: if the project has none, the full template file is created. If `CLAUDE.md` already exists, missing kit sections are appended (heading by heading, no duplicates), and a stale How to answer me section is updated
- `.snapshots/`, the only hidden folder

This script does not write a settings file. Command files already in the project are refreshed from the template, with a backup written first if the file changed. `--force` also refreshes a command that already matches the template. Restart Claude Code after the commands are installed so `/` lists them.

## One folder, one input

Every file sits in the project folder. The first word of the name says who owns it.

- `owner-requirements.md` is yours, and the only file you change. `/10x-req` creates it with `## Current target`, `## Target history`, `## Task`, and `## Notes`. The first `/10x-req <text>` (the interview prompt) goes under Task. Change the slice or the eval bar only with `/10x-req`, such as `/10x-req build slice 3`. That replaces Current target, and the old target moves into Target history (newest first, with the time). A Notes line does not move the target. Everything else goes under Notes, one line each, newest last. Bare `/10x-req` picks up your decisions, client answers, and corrections from the chat since the last `/10x-req`. It does not rebuild. `/10x-build` and `/10x-rebuild` read Current target, not the latest Notes line. Run `/10x-rebuild` after a change.
- `agent-summary.md` is the one file you read. It is a running trail, newest entry on top. Every command prepends one entry.
- `agent-questions.md`, `agent-decisions.md`, `agent-slices.md`, `agent-evals.md`, `agent-eval-results.md`, `agent-changelog.md`, and `agent-demo.md` are written by the agent for its own use. You only read them if you choose to. If one is edited by hand, the next `/10x-rebuild` overwrites it from `owner-requirements.md` and logs that in `agent-changelog.md`.
- Code reads its values from the machine table at the bottom of `agent-decisions.md`. That is simpler than a second hidden file, and the agent keeps the table in sync with the readable items above it. You never open it.

Start with `agent-summary.md`. It is a running trail, newest entry on top.

The prompts in `.claude/commands/` also work pasted into a chat tool. The full text is in `prompt-cheatsheet.md`.

The slash-command skills (`/explore-overview`, `/design-plan`, `/build-slice`, `/explain`) still write under `notes/`. Use one flow in a session, not both.

See `examples/agent-summary.sample.md`, `examples/owner-requirements.sample.md`, `examples/agent-decisions.sample.md`, and `examples/agent-slices.sample.md` for what those files look like.

## Three slices

`/10x-blockers` outlines exactly three slices in `agent-questions.md`. `/10x-build` writes them to `agent-slices.md` and builds the slice named in Current target (default slice 1, the lowest hanging fruit: highest volume, clearest rule), within the time cap, fanning out subagents. Slice 2 is higher stakes: harder or riskier, with greater value. Slice 3 is the all-out play: maximum return, maximum work, and maximum risk. For slices 2 and 3, the agent lists the client questions to ask before building, plus a one-line value and risk note. To move on, type `/10x-req build slice 2`, then `/10x-rebuild`. The same pattern works for slice 3.

## Permission prompts

This template does not ship a settings file. To cut permission prompts, run `/sandbox` in the session and pick auto-allow, or use `--dangerously-skip-permissions` only in a throwaway practice folder with no secrets, and only inside a container or VM. Never use bypass in a real interview, and never in a folder that has keys, credentials, or customer data.

Custom commands are Markdown files in `.claude/commands/`. The file name is the command name, and `$ARGUMENTS` holds what you type after it.
