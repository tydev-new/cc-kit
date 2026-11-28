# cc-kit

A small Claude Code setup for timed build sessions on an unfamiliar codebase: orient fast, pick one valuable slice, build it, verify it, and explain it.

## Set up a fresh Linux VM

```bash
git clone https://github.com/tydev-new/cc-kit ~/cc-kit && bash ~/cc-kit/vm-setup.sh && bash ~/cc-kit/install.sh
tmux new -s work
```

Then `cd` into the project, run `bash ~/cc-kit/preflight.sh` (read-only, about a minute), and start `claude` (restart it if it was already running). Both setup scripts are safe to re-run. `vm-setup.sh` skips package installs when there is no root or passwordless sudo.

No clone possible (no network, private repo, or not allowed)? Paste or run `bootstrap-paste.sh`: it recreates everything in `~/.claude/` with no clone and no network. If even that is not allowed, type the 5-line CLAUDE.md shown at the top of that script.

The interview rules say nothing leaves the VM and the VM's own Claude Code must be used. Do not run `/login` or paste your own key.

## What's inside

| File | Purpose |
|---|---|
| `CLAUDE.md` | Working agreement: outcome first, 2 to 3 demoable slices and wait, read the whole plan, follow existing patterns, flag don't fix, evidence before "done", review at about minute 33, a decision log with the rejected alternative, nothing leaves the VM. IMPORTANT is on two rules only: records and evidence. |
| `agents/codebase-mapper.md` | Runs once, read-only, aimed at the request. At most 15 bullets with file:line, ending with the test command and whether tests pass. The main session saves the report to `## Map` at the top of `NOTES.md`. |
| `agents/qa-tester.md` | Adversarial tester after the first working slice and before you stop. Reports bugs it is at least 80% sure of and doesn't fix them. |
| `skills/inspect-records/SKILL.md` | Skill Claude loads on its own when exploring data files: shape, quality, links to the code, sensitive fields. Read-only, with find, head, wc and python3 fallbacks when fd, mlr or jq are missing. |
| `commands/question.md` | `/question <task text>`: read-only goal and definition of done, hidden requirements, 3 to 5 questions for the interviewer, out of scope, a first slice. One screen. |
| `commands/explain.md` | `/explain` starts from the diff, then reads `NOTES.md` (including the Map), and drafts the talk outline with "why this was the best thing to build" and the hardest questions. Output stays on the VM. |
| `settings.json` | Deny rules, merged into `~/.claude/settings.json` by `install.sh`. Two groups: `git push`, `scp`, `rsync` and `sftp` (nothing leaves the VM), and `Edit`/`Write` on `records/**`, `data/**` and `extracted/**` (the main records lock). The rule syntax needs checking on the VM's Claude Code version. |
| `lock-records.sh` | Backup records lock: `chmod -R a-w` on `records/`, `data/` and `extracted/` (whichever exist), a warning if you don't own the files, and `--unlock` to undo. Catches Bash writes the Edit/Write rules can't see. Doesn't stop root. |
| `preflight.sh` | Read-only check of tools, versions, sudo, pytest, and the repo layout. |
| `vm-setup.sh` | Installs tmux, ripgrep and jq (needs sudo) and writes a tmux config with mouse mode. |
| `install.sh` | Copies the Claude Code config into `~/.claude/`, backing up anything it would replace, and merges the deny rules (existing rules are kept). |
| `bootstrap-paste.sh` | Generated, self-contained copy of the config for when the kit cannot be cloned (it also writes `lock-records.sh` to `~/.claude/`). Regenerate with `bash tools/gen-bootstrap.sh` if any config file changes. |
| `tools/gen-bootstrap.sh` | Rebuilds `bootstrap-paste.sh` from the kit files. |
| `cases/` | Practice cases that simulate the Ode live build: a small company repo, messy records and a customer brief. Start at `cases/README.md`. |

## Protecting the records (two layers)

1. **Main layer: `settings.json` deny rules.** `Edit(records/**)` and `Write(records/**)` (and the same for `data/` and `extracted/`) stop Claude's file tools from changing the data. Paths are relative to where you start `claude`, so start it in the project root. These rules are installed with `install.sh`.
2. **Backup layer: `lock-records.sh`.** Run `bash ~/cc-kit/lock-records.sh` in the project root after the mapper has run. It makes the folders read-only with chmod, which also stops writes done through Bash (`sed -i`, `>`, a script). It warns if you don't own the files and doesn't stop root. `--unlock` undoes it. Write scratch output to `/tmp`.
3. **Third layer: the CLAUDE.md rule.** Guidance only.

Check on the VM before relying on them: the path-pattern syntax depends on the Claude Code version. Run `/permissions` to see the active deny rules, then ask Claude to edit a file under `records/` and confirm it is refused. If the patterns don't match, the chmod layer still holds.

Everything installs to `~/.claude/` (user level), not the project's `.claude/`, so it stays out of the project repo and loads alongside any `CLAUDE.md` the project already has. Clone this kit into your home folder, never inside the project.

## Confirm

In Claude Code:

- `/memory` lists `~/.claude/CLAUDE.md`.
- Ask "what subagents and skills do you have?" It should list `codebase-mapper`, `qa-tester` and `inspect-records`.
- Typing `/` shows `/explain` and `/question`.
- `/permissions` lists the deny rules, including `Edit(records/**)`.

## tmux with the mouse

Mouse mode is on: click a pane to switch, drag a border to resize, scroll to see history, right-click for split and zoom. Hold Option (iTerm2, Terminal) or Shift (Ghostty) while dragging to copy text normally.

Keys you still need: `Ctrl-b %` split side by side, `Ctrl-b "` split top and bottom, `Ctrl-b z` zoom, `Ctrl-b d` detach, `tmux attach -t work` reattach.

## Suggested flow for a 40 + 10 minute session

These minute marks are our own plan, not a published schedule.

- **0 to 3 min.** While the case is explained, run `/question` and start `codebase-mapper`. Ask your top 2 questions.
- **3 to 10 min, orient.** Read the map (saved in `NOTES.md`), look at the records yourself with `less -N` or `head`, and start the parking lot.
- **10 to 13 min, choose.** Read the whole plan, reply with numbers, say why aloud, and log the choice and the best rejected alternative.
- **13 to 30 min, build.** Thin slice on real data first, then one addition at a time. Commit each working step. Run `qa-tester` after the first working slice.
- **30 to 36 min, verify.** Review the diff yourself, `/code-review low`, `qa-tester` again, and write what is unverified into `NOTES.md`.
- **36 to 40 min.** Stop coding, commit, run `/explain`, and fix any claim you can't defend.
- **Last 10 min, explain.** Need, what you found, why this was the best thing to build and what you rejected, what you built with a short demo, risks, next steps.

## License

MIT
