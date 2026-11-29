# cc-kit

Claude Code skills for a timed live build on an unfamiliar codebase: Explore, Design, Build, then Present.

`interview-runbook.md` is the checklist. Keep it open on your own computer. The VM setup does not copy it, open it, or start a timer. The clock stays on your own computer.

The skills are procedures you trigger. They do not choose the slice.

## One command

After the kit is on the VM:

```bash
git clone https://github.com/tydev-new/cc-kit.git ~/cc-kit
bash ~/cc-kit/vm-setup.sh
```

`vm-setup.sh` is safe to re-run. It:

1. Installs `nano` and `tmux` if they are not on PATH. It detects apt-get, dnf, yum, or apk, and uses sudo only when you are not root.
2. Merges mouse selection and an OSC 52 clipboard into `~/.tmux.conf`.
3. Runs `install.sh`, which copies these skills into `~/.claude/skills/`: `explore-overview`, `explore-slice`, `design-alts`, `design-decide`, `design-plan`, `build-slice`, `explain`.
4. Merges off-VM deny rules (`git push`, `scp`, `rsync`, `sftp`) into `~/.claude/settings.json`. Existing rules are kept.

It does not start Claude. It does not write or edit a user or project `CLAUDE.md`. It does not copy the runbook onto the VM. It does not install or start a timer. It does not install anything under `agents/` or `commands/`. If a previous install left `~/.claude/commands/explain.md`, that file is moved aside so it does not conflict with `~/.claude/skills/explain/SKILL.md`.

Suggested tmux session. The script prints this and does not run it. It does not open the runbook:

```bash
tmux new-session -s interview \; split-window -h
```

Start `claude` yourself in one pane, from the project directory. Use the other pane for a shell (`less`, tests, `git diff`). Keep the runbook and the clock on your own computer.

Then, from the project directory: `bash ~/cc-kit/preflight.sh`

No clone possible? Paste or run `bootstrap-paste.sh`. It installs the same skills, the deny rules, `lock-records.sh`, and the tmux clipboard lines, with no network. It also leaves `CLAUDE.md` alone, does not copy the runbook, and does not start a timer or Claude. Regenerate it with `bash tools/gen-bootstrap.sh` when kit files change.

Clone this kit into your home folder, never inside the customer's project.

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

Follow `interview-runbook.md` on your own computer. Minute marks live there, not in a file the VM setup installs.

| Stage | You type | Mode |
|---|---|---|
| Explore | `/explore-overview`, then `/explore-slice`. Confirm the constraints-and-resources list. Lock the records path. | Stay out of plan mode so the notes files can be written |
| Design | `/design-alts`. Run `/design-decide` only if the answers change the pick. Then `/design-plan`. The plan starts with three checks: covers the feature, respects the confirmed constraints, simplest option. | Plan mode |
| Build | `/build-slice` | Leave plan mode. Auto, or accept-edits. Not bypass |
| Present | `/explain` | You talk. Claude does not present |

After Explore names the records path, lock that path:

```bash
bash ~/cc-kit/lock-records.sh path/to/records
```

Pass the path. The script does not search for `records/`, `data/`, or `extracted/`. It does not chmod database files, because SQLite breaks when the file mode changes. Copy a database to `/tmp` and query the copy. `--unlock` with the same path undoes the lock.

Guardrails on the VM are plan mode, auto or accept-edits, Esc, the off-VM deny rules, and `lock-records.sh`. The playbook itself is the skills plus the runbook on your computer.

## What's inside

| File | On the VM? |
|---|---|
| `skills/*/SKILL.md` | Installed under `~/.claude/skills/`. Each has `disable-model-invocation: true`. |
| `interview-runbook.md` | Repo only. Open it on your own computer. Setup does not copy it. |
| `vm-setup.sh` | The one setup command. |
| `install.sh` | Skills and deny rules. `vm-setup.sh` calls it. |
| `settings.json` | `git push`, `scp`, `rsync`, `sftp`. No hard-coded records path denies. |
| `lock-records.sh` | You run it with the records path from the Explore notes. |
| `preflight.sh` | Read-only check of tools and the repo. Not part of install. |
| `bootstrap-paste.sh` | Same Claude-side install when the kit cannot be cloned. |
| `agents/`, `commands/`, `skills/inspect-records/` | History. Not installed. |
| `cases/timer.sh` | Not installed or started. Use a clock on your own computer. |
| `cases/` | Practice cases. Start at `cases/README.md`. |

There is no kit `CLAUDE.md`. Setup does not create `~/.claude/cc-kit.md` and does not add an import line to `~/.claude/CLAUDE.md`.

## Confirm

- Typing `/` lists the seven skills above.
- The kit does not add custom subagents.
- `/permissions` lists deny rules for `git push`, `scp`, `rsync`, and `sftp`.
- `~/.claude/CLAUDE.md` and the project's `CLAUDE.md` are unchanged.
- `~/interview-runbook.md` was not created.

## License

MIT
