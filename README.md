# cc-kit

Claude Code skills for a timed live build on an unfamiliar codebase. Four stages: Explore, Design, Build and test, Present.

A slice is the one feature you will actually build and demo. The skills are procedures you trigger. They do not choose the slice. There are no custom subagents. Use the built-in Explore subagent, plan mode, `/diff`, and `/code-review low`. Never `/code-review ultra`. If `/code-review` is missing, skip review. Do not use `/review` as a substitute. `/explain` stays in the main session.

`interview-runbook.md` is the checklist for the hour. Keep it open on your own computer. Setup does not copy it, open it, or start a timer. The talk split is in the runbook.

Our practice timing is a 45-minute build plus a 5 minute buffer, 50 minutes total. Setup is before the clock. Claude has 20 minutes: overview 3, slice 2, plan 2, build 11, explain 2. You have 25: explore read/pick 4, skim map 2, say plan and checks 4, review and diff 4, present including the demo and the score 11. Always stop coding at least 5 minutes before the talk. The clock is in `interview-runbook.md`.

## Install

On the VM, one command:

```bash
wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash
```

No internet on the VM: paste `setup.sh` into the shell instead.

That installs nano and tmux and the five skills, then runs a read-only preflight. Safe to re-run. `setup.sh` contains the skills. It does not clone the repo or download any other kit file. It does not write a kit directory. The copies in `setup.sh` come from `skills/*/SKILL.md`, which stays the source of truth.

`setup.sh` is safe to re-run. It:

1. Checks `nano` and `tmux` with `command -v`. It installs only the ones that are missing, and prints each as found or installed. If both are already on PATH, it does not call the package manager or sudo for them. It detects apt-get, dnf, yum, or apk, and uses sudo only when you are not root and a package is actually missing.
2. Merges mouse selection and an OSC 52 clipboard into `~/.tmux.conf`.
3. Installs these skills into `~/.claude/skills/` (or `$CLAUDE_CONFIG_DIR/skills/`): `explore-overview`, `explore-slice`, `design-plan`, `build-slice`, `explain`. A re-run removes retired skills if a previous install left them (`design-alts`, `design-decide`, `inspect-records`), and moves `~/.claude/commands/explain.md` aside when that old command is present.
4. Runs the preflight checks (tools, versions, repo, terminal).

Run the checks again without installing:

```bash
bash setup.sh --check
```

If the file is not on the VM:

```bash
wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- --check
```

It does not start Claude. It does not write or edit a user or project `CLAUDE.md`. It does not create or edit `~/.claude/settings.json`. It does not ship or write `CLAUDE.md` or `~/.claude/cc-kit.md`. It does not copy the runbook onto the VM. It does not install or start a timer. It does not install anything under `agents/` or `commands/`.

Suggested tmux session. The script prints this and does not run it:

```bash
tmux new-session -s interview \; split-window -h
```

Start `claude` yourself in one pane, from the project directory. Use the other pane for a shell (`less`, tests, `git diff`). Keep the runbook and the clock on your own computer.

Before the clock, from the project directory, record the starting commit with `git rev-parse --short HEAD`. If there is no `.git` folder, `git init` and make a baseline commit first. Shift+Tab should show auto mode. If it does not, use accept-edits. Type `/` and confirm the kit commands and `/code-review` are listed.

## Live-build project template

The live-build prompt flow uses a project template under `templates/live-build/`. Setup does not copy it. To add it to a project, run this from the project folder:

```bash
curl -sL https://github.com/tydev-new/cc-kit/archive/refs/heads/main.tar.gz | tar xz -C /tmp && bash /tmp/cc-kit-main/tools/10x.sh .
```

Linux:

```bash
wget -qO- https://github.com/tydev-new/cc-kit/archive/refs/heads/main.tar.gz | tar xz -C /tmp && bash /tmp/cc-kit-main/tools/10x.sh .
```

Or from the kit repo: `bash tools/10x.sh /path/to/project`

That writes three slash commands in `.claude/commands/` (`/10x-req`, `/10x-build`, `/10x-reset`) and `.snapshots/`. If the project has no `CLAUDE.md`, it writes one from the template. If `CLAUDE.md` already exists, missing kit sections are appended (heading by heading, no duplicates), and a stale How to answer me section is updated. Command files already in the project are refreshed from the template, with a backup written first if the file changed. `--force` also refreshes a command that already matches the template. The script does not write `settings.json`. Restart Claude Code so `/` lists the commands.

One folder, one input. Every file sits in the project folder, and the first word of the name says who owns it:

- `owner-requirements.md` is yours, and the only file you change. `/10x-req` creates it with `## Current target`, `## Target history`, `## Task`, and `## Notes`. The first `/10x-req <text>` (the interview prompt) goes under Task. Change the slice or the eval bar only with `/10x-req`, such as `/10x-req build slice 3`. That replaces Current target, and the old target moves into Target history (newest first, with the time). A Notes line does not move the target. Everything else goes under Notes. Bare `/10x-req` picks up your decisions and client answers from the chat. It does not build. `/10x-build` reads Current target, not the latest Notes line.
- `agent-summary.md` is the one file you read. The Slice board is on top, and a running trail is below it, newest entry on top. Every command except `/10x-reset` prepends one entry.
- `agent-rules.md` is written by the agent for its own use. You only read it if you choose to. It holds the business rules, the on/off switches, the test set, and the machine table that code reads. A hand edit is overwritten from `owner-requirements.md` on the next `/10x-build`, and noted in the Changes line of the summary entry.
- `.snapshots/` holds copies of those files after each run, for diffing, and the dated `reset-` folders that `/10x-reset` makes. It is the only hidden item.

Run `/10x-req` with the client’s prompt, then `/10x-build`. The first build prints a short product-first walkthrough (Product, Workflow, Today's task, Inputs, What we do, Output, Code pointers) and a three-slice plan, then builds Slice 1 without waiting unless it hits an absolute blocker. Read **Assumptions to confirm** in the latest summary entry and record answers with `/10x-req`. For the next slice, explicitly select it with `/10x-req build slice 2` (or slice 3), then run `/10x-build`. A number, as in `/10x-build 8`, caps the whole call. Leave a final walkthrough buffer before the interview hard stop. Use `/10x-reset` only if you need to start over. See [walkthroughs for the three practice cases](templates/live-build/examples/project-walkthroughs.md).

The step-by-step prompts, with full text for pasting into a chat tool, are in `templates/live-build/prompt-cheatsheet.md`. See `templates/live-build/examples/agent-summary.sample.md` and `templates/live-build/examples/owner-requirements.sample.md` for what those files look like. `/10x-build` proposes exactly three slices and builds the slice named in Current target (default slice 1). To move on, type `/10x-req build slice 2`, then `/10x-build`.

The slash-command skills still write under `notes/`. Use one flow in a session, not both.

### Permission prompts

The template does not ship a settings file. To cut permission prompts, run `/sandbox` in the session and pick auto-allow, or use `--dangerously-skip-permissions` only in a throwaway practice folder with no secrets, and only inside a container or VM. Never use bypass in a real interview, and never in a folder that has keys, credentials, or customer data.

See `templates/live-build/README.md` for the copy steps.

## Mouse copy over SSH

There is no display and no xclip. `set -g mouse on` lets you select text with the mouse inside tmux. `set -s set-clipboard on` sends that selection to the local terminal with OSC 52.

If `~/.tmux.conf` does not exist, setup writes those two settings and a longer scrollback. If it already exists, setup appends a marked block:

```
# BEGIN cc-kit tmux
set -g mouse on
set -s set-clipboard on
# END cc-kit tmux
```

Only the missing lines are added. If both settings are already present, or the marked block is already there, the file is left alone.

If tmux is already running, start a new server or run `tmux source-file ~/.tmux.conf` so the file is read.

If the terminal blocks OSC 52, hold Shift and drag. That bypasses tmux and uses the local terminal's own selection. Some terminals and SSH paths drop OSC 52 even when tmux sends it. Shift-drag is the fallback.

## Flow

Follow `interview-runbook.md` on your own computer.

| Stage | You type | Mode |
|---|---|---|
| Explore | `/explore-overview` with the customer request. It writes `notes/project-overview.md` (summary card, then a constraints list and 2 or 3 candidate slices). You pick. Then `/explore-slice`, which reads that file and writes `notes/feature-map.md`. | Stay out of plan mode so the notes files can be written |
| Design | One `/design-plan`. It reads the explore notes. Read the three checks in order: covers the feature, respects the constraints, simplest option. Say the verification checks aloud, including the score check and its pass bar. After you approve and leave plan mode, it writes `notes/plan.md` with the summary card on top. | Plan mode until you approve, then leave plan mode so `notes/plan.md` can be written |
| Build and test | `/build-slice` reads `notes/plan.md`. A path argument overrides that file. It writes a test map to `notes/verify-results.md` first, then continues. Every slice gets a committed score script you can rerun in the demo. Two commits. | Auto, or accept-edits. Never bypass |
| Present | `/explain` reads `notes/plan.md` and the other notes, against the starting commit from setup. | You talk. Claude does not present |

Pick the slice during your 4 minute read, no later than minute 7. Say what you are building and why, and ask whether you missed a hard constraint. During the 2 minute skim (minutes 9 to 11), ask at most 4 feature-detail questions from `notes/feature-map.md`. If an answer kills the slice, switch to the runner-up.

Optional, after you have looked at the records:

```bash
chmod -R a-w <path>
# undo: chmod -R u+w <path>
```

Skip a database file. Copy that file to `/tmp` instead.

During your 4 minute review (minutes 28 to 32), you may run `/diff`, then `/code-review low`, and only before `/explain`. Never `/code-review ultra`. If `/code-review` is missing, skip review. Do not use `/review` as a substitute. After that review, findings are talking points only.

Guardrails on the VM are plan mode, auto or accept-edits, and Esc.

## What's inside

| File | On the VM? |
|---|---|
| `skills/*/SKILL.md` | Source for the five skills. `setup.sh` installs the same text under `~/.claude/skills/`. Each has `disable-model-invocation: true`. |
| `interview-runbook.md` | Repo only. Open it on your own computer. Setup does not copy it. |
| `setup.sh` | The one install command. Installs nano, tmux, and the skills, then runs the preflight. `bash setup.sh --check` runs the preflight only. |
| `templates/live-build/` | Not installed by setup. Copy into a project with `bash tools/10x.sh /path/to/project`. It has the slash commands, `CLAUDE.md`, and `prompt-cheatsheet.md`. |
| `tools/10x.sh` | Opt-in. Writes the live-build commands and `CLAUDE.md`. Does not change `~/.claude`. Does not write `settings.json`. |
| `cases/timer.sh` | Not installed or started. Use a clock on your own computer. |
| `cases/` | Practice cases. Start at `cases/README.md`. |

There is no kit `CLAUDE.md`. Setup does not create `~/.claude/cc-kit.md` and does not edit `~/.claude/CLAUDE.md` or the project's `CLAUDE.md`.

## Confirm

- Typing `/` lists `explore-overview`, `explore-slice`, `design-plan`, `build-slice`, and `explain`, plus `/code-review` when that built-in is installed.
- The kit does not add custom subagents.
- Setup does not create or edit `~/.claude/settings.json`, and it does not copy the live-build template.
- `~/.claude/CLAUDE.md` is unchanged by setup. A project's `CLAUDE.md` is unchanged unless you run `tools/10x.sh` on that project.
- `~/interview-runbook.md` was not created.

## License

MIT
