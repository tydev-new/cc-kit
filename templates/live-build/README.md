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

- `.claude/commands/`: the three slash commands `/10x-req`, `/10x-build`, and `/10x-reset`
- `CLAUDE.md`: if the project has none, the full template file is created. If `CLAUDE.md` already exists, missing kit sections are appended (heading by heading, no duplicates), and a stale How to answer me section is updated
- `.snapshots/`, the only hidden folder

This script does not write a settings file. Command files already in the project are refreshed from the template, with a backup written first if the file changed. `--force` also refreshes a command that already matches the template. Restart Claude Code after the commands are installed so `/` lists them.

## One folder, one input

Every file sits in the project folder. The first word of the name says who owns it.

- `owner-requirements.md` is yours, and the only file you change. `/10x-req` creates it with `## Current target`, `## Target history`, `## Task`, and `## Notes`. The first `/10x-req <text>` (the interview prompt) goes under Task. Change the slice or the eval bar only with `/10x-req`, such as `/10x-req build slice 3`. That replaces Current target, and the old target moves into Target history (newest first, with the time). A Notes line does not move the target. Everything else goes under Notes, one line each, newest last. Bare `/10x-req` picks up your decisions, client answers, and corrections from the chat since the last `/10x-req`. It does not build. `/10x-build` reads Current target, not the latest Notes line.
- `agent-summary.md` is the one file you read. The Slice board is on top, and a running trail is below it, newest entry on top. Every command except `/10x-reset` prepends one entry.
- `agent-rules.md` is written by the agent for its own use. You only read it if you choose to. It holds the business rules, the on/off switches, the test set, and the machine table that code reads. If it is edited by hand, the next `/10x-build` overwrites it from `owner-requirements.md` and notes that in the Changes line of the summary entry.
- Code reads its values from the machine table at the bottom of `agent-rules.md`. You never open it.
- `.snapshots/` holds copies of those files after each run, for diffing, and the dated `reset-` folders that `/10x-reset` makes. It is the only hidden folder.

Start with `agent-summary.md`. The Slice board is on top, and the trail is below it, newest entry on top.

Run `/10x-req` with the client’s prompt, then `/10x-build`. The first build prints a short product-first walkthrough (Product, Workflow, Today's task, Inputs, What we do, Output, Code pointers) and a three-slice plan, then builds Slice 1 without waiting unless it hits an absolute blocker. Read **Assumptions to confirm** in the latest summary entry and record answers with `/10x-req`. For the next slice, explicitly select it with `/10x-req build slice 2` (or slice 3), then run `/10x-build`. A number, as in `/10x-build 8`, caps the whole call. Leave a final walkthrough buffer before the interview hard stop. Use `/10x-reset` only if you need to start over. See [walkthroughs for the three practice cases](examples/project-walkthroughs.md).

The prompts in `.claude/commands/` also work pasted into a chat tool. The full text is in `prompt-cheatsheet.md`.

The slash-command skills (`/explore-overview`, `/design-plan`, `/build-slice`, `/explain`) still write under `notes/`. Use one flow in a session, not both.

See `examples/agent-summary.sample.md` and `examples/owner-requirements.sample.md` for what those files look like.

## Three slices

`/10x-build` proposes exactly three slices once no blocker question is open (or on `go`): slice 1 finds the problem (read-only, safe, and built automatically), slice 2 sharpens it, and slice 3 stops the bad outcome. It builds the slice named in Current target (default slice 1), within the build time cap (5 minutes unless you set a number, for example `/10x-build 8`), fanning out subagents. Do not build slice 2 or slice 3 until you say so. For slices 2 and 3, the agent lists the client questions to ask before building, plus a one-line value and risk note. To move on, type `/10x-req build slice 2`, then `/10x-build`. The same pattern works for slice 3.

## Permission prompts

This template does not ship a settings file. To cut permission prompts, run `/sandbox` in the session and pick auto-allow, or use `--dangerously-skip-permissions` only in a throwaway practice folder with no secrets, and only inside a container or VM. Never use bypass in a real interview, and never in a folder that has keys, credentials, or customer data.

Custom commands are Markdown files in `.claude/commands/`. The file name is the command name, and `$ARGUMENTS` holds what you type after it.
