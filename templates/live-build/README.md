# Live-build project template

Copy this folder into the customer project at the start of a practice or interview build. Setup does not do this for you, and it does not edit `CLAUDE.md` or any settings file.

From the kit repo:

```bash
bash tools/apply-live-build-template.sh /path/to/project
```

That writes, if they are not already present:

- `.claude/settings.json`: an allow list so auto mode stops asking for routine work, and deny rules for `.env`, `secrets/`, off-machine copy, and writes under `records/`, `data/`, and `extracted/`
- `CLAUDE.md`: reply shape, folder convention, and build rules
- `requirements.md`: a stub. Paste the opening prompt under Task. Append each client answer as one line under Notes.
- `out/` for agent output, and `.snapshots/` at the top

Existing files are left alone unless you pass `--force`.

The files you edit stay at the top of the project: `requirements.md`, `assumptions.yaml`, `slices.yaml`, `design.yaml`, and `evals.yaml`. The agent fills the yaml files. You edit them when you want to change a layer. Everything the agent reports goes in `out/` (`summary.md`, eval results, demo notes, `CHANGELOG.md`). `.snapshots/` stays at the top, hidden.

This template is for the live-build prompt flow in `prompt-cheatsheet.md`: start files, find blockers, record answers, build, rebuild, and demo. The slash-command skills (`/explore-overview`, `/design-plan`, `/build-slice`, `/explain`) still write under `notes/`. Use one flow in a session, not both.

## Fewer permission prompts

The allow list pre-approves python, pytest, `pip install -r`, git status, diff, add, commit, and log, plus ls, cat, head, diff, mkdir, cp, and mv, and Edit and Write in the project. Deny rules still win: the agent cannot read `.env` or `secrets/`, cannot write the records folders, and cannot git push, scp, rsync, or sftp.

Allow rules in a project file apply only after you accept the workspace trust dialog for that folder. If auto mode still asks, check `/permissions` and trust the project folder.

To cut more Bash prompts, run `/sandbox` in the session and pick auto-allow. Sandbox puts shell commands inside an OS-level boundary. It does not cover Edit, Write, or other non-shell tools. `/sandbox` alone is fine. Do not combine sandbox with bypass.

`--dangerously-skip-permissions` (bypass) is only for a throwaway practice folder with no secrets, and only inside a container or VM. Never use it in a real interview, and never in a folder that has keys, credentials, or customer data. Do not put keys in this template or in the project.

The permission rule syntax follows current Claude Code docs: `Tool` or `Tool(specifier)`, for example `Bash(pytest *)` and `Read(./.env)`. Deny is checked first, then ask, then allow. The `:*` suffix (`Bash(git push:*)`) means the same as a trailing ` *`.
