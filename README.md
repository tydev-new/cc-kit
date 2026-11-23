# cc-kit

A small Claude Code setup for timed build sessions on an unfamiliar codebase: orient fast, pick one valuable slice, build it, verify it, and explain it.

## Set up a fresh Linux VM

```bash
git clone https://github.com/tydev-new/cc-kit ~/cc-kit && bash ~/cc-kit/vm-setup.sh && bash ~/cc-kit/install.sh
tmux new -s work
```

Then `cd` into the project and run `claude` (restart it if it was already running).

Add `--duckdb` to `vm-setup.sh` to also install the DuckDB CLI. Both scripts are safe to re-run.

## What's inside

| File | Purpose |
|---|---|
| `CLAUDE.md` | Working agreement: orient first, propose 2 to 3 slices and wait, follow existing patterns, verify before "done", keep `NOTES.md` as a decisions log. |
| `agents/codebase-mapper.md` | Read-only map of stack, run and test commands, layout, data model, where the request fits, and risks. |
| `agents/qa-tester.md` | Adversarial tester after each working slice. Reports bugs it is at least 80% sure of and doesn't fix them. |
| `agents/architect.md` | Optional, read-only. How a change should fit the existing code, and the hard-to-reverse choices. |
| `skills/inspect-records/SKILL.md` | Skill Claude loads on its own when exploring data files: shape, quality, links to the code, sensitive fields. Read-only. |
| `commands/explain.md` | `/explain` turns `NOTES.md` and the diff into a talk outline, plus likely questions. |
| `vm-setup.sh` | Installs tmux, ripgrep, fd, jq, tree, bat, sqlite3, miller, cloc, httpie and htop; turns on tmux mouse mode; prints the environment. |
| `install.sh` | Copies the Claude Code config into `~/.claude/`, backing up anything it would replace. |

Everything installs to `~/.claude/` (user level), not the project's `.claude/`, so it stays out of the project repo and loads alongside any `CLAUDE.md` the project already has. Clone this kit into your home folder, never inside the project.

## Confirm

In Claude Code:

- `/memory` lists `~/.claude/CLAUDE.md`.
- `/agents` lists `codebase-mapper`, `qa-tester` and `architect`.
- Typing `/explain` shows the command.
- Asking "what skills do you have?" lists `inspect-records`.

## tmux with the mouse

Mouse mode is on: click a pane to switch, drag a border to resize, scroll to see history, right-click for split and zoom. Hold Option (iTerm2, Terminal) or Shift (Ghostty) while dragging to copy text normally.

Keys you still need: `Ctrl-b %` split side by side, `Ctrl-b "` split top and bottom, `Ctrl-b z` zoom, `Ctrl-b d` detach, `tmux attach -t work` reattach.

## Suggested flow for a 40 + 10 minute session

- **0 to 10 min, orient.** Run `codebase-mapper` while you inspect the data yourself in a second pane. Pick one slice from Claude's 2 to 3 options and say why.
- **10 to 35 min, build.** Thin slice on real data first, then one addition at a time. Commit each working step. Run `qa-tester` after the first working slice and again near the end.
- **35 to 40 min.** Stop coding, commit, run `/explain`, read the diff yourself, and fix any claim you can't defend.
- **Last 10 min, explain.** Need, what you found, options, what you built and why, demo, risks, next steps.

## License

MIT
