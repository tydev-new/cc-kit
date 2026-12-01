# Live-build project template

Copy this into the customer project at the start of a practice or interview build. Setup does not do this for you, and it does not edit `CLAUDE.md` or any settings file.

From the kit repo:

```bash
bash tools/apply-live-build-template.sh /path/to/project
```

That writes, if they are not already present:

- `.claude/settings.json`: an allow list so auto mode stops asking for routine work, and deny rules for `.env`, `secrets/`, off-machine copy, and writes under `records/`, `data/`, and `extracted/`
- `.claude/commands/`: the five slash commands `/10x-blockers`, `/10x-req`, `/10x-build`, `/10x-rebuild`, and `/10x-demo`
- `CLAUDE.md`: the file layout, the reply shape, and the records and secrets rules
- `.snapshots/`, the only hidden folder

Existing files are left alone unless you pass `--force`. Restart Claude Code after the commands are installed so `/` lists them.

## One folder, one input

Every file sits in the project folder. The first word of the name says who owns it.

- `owner-requirements.md` is yours, and the only file you change. `/10x-req` creates it with `## Task` and `## Notes`. The first `/10x-req <text>` (the interview prompt) goes under Task. Later ones go under Notes, one line each, newest last. Bare `/10x-req` picks up your decisions, client answers, and corrections from the chat since the last `/10x-req`. It echoes what it added and does not rebuild. Run `/10x-rebuild` after.
- `agent-questions.md`, `agent-summary.md`, `agent-decisions.md`, `agent-slices.md`, `agent-evals.md`, `agent-eval-results.md`, `agent-changelog.md`, and `agent-demo.md` are written by the agent. You only read them. If one is edited by hand, the next `/10x-rebuild` overwrites it from `owner-requirements.md` and logs that in `agent-changelog.md`.
- Code reads its values from the machine table at the bottom of `agent-decisions.md`. That is simpler than a second hidden file, and the agent keeps the table in sync with the readable items above it. You never open it.

Start with `agent-summary.md`.

The prompts in `.claude/commands/` also work pasted into a chat tool. The full text is in `prompt-cheatsheet.md`.

The slash-command skills (`/explore-overview`, `/design-plan`, `/build-slice`, `/explain`) still write under `notes/`. Use one flow in a session, not both.

See `examples/agent-decisions.sample.md` and `examples/agent-slices.sample.md` for what those agent files look like.

## Three slices

`/10x-blockers` outlines exactly three slices in `agent-questions.md`. `/10x-build` writes them to `agent-slices.md` and builds only slice 1 (the lowest hanging fruit: highest volume, clearest rule), within the time cap, fanning out subagents. Slice 2 is higher stakes: harder or riskier, with greater value. Slice 3 is the all-out play: maximum return, maximum work, and maximum risk. For slices 2 and 3, the agent lists the client questions to ask before building, plus a one-line value and risk note. To move on, type `/10x-req build slice 2`, then `/10x-rebuild`. The same pattern works for slice 3.

## Fewer permission prompts

The allow list pre-approves python, pytest, `pip install -r`, git status, diff, add, commit, and log, plus ls, cat, head, diff, mkdir, cp, and mv, and Edit and Write in the project. Deny rules still win: the agent cannot read `.env` or `secrets/`, cannot write the records folders, and cannot git push, scp, rsync, or sftp.

Allow rules in a project file apply only after you accept the workspace trust dialog for that folder. If auto mode still asks, check `/permissions` and trust the project folder.

To cut more Bash prompts, run `/sandbox` in the session and pick auto-allow. Sandbox puts shell commands inside an OS-level boundary. It does not cover Edit, Write, or other non-shell tools. `/sandbox` alone is fine. Do not combine sandbox with bypass.

`--dangerously-skip-permissions` (bypass) is only for a throwaway practice folder with no secrets, and only inside a container or VM. Never use it in a real interview, and never in a folder that has keys, credentials, or customer data. Do not put keys in this template or in the project.

The permission rule syntax follows current Claude Code docs: `Tool` or `Tool(specifier)`, for example `Bash(pytest *)` and `Read(./.env)`. Deny is checked first, then ask, then allow. The `:*` suffix (`Bash(git push:*)`) means the same as a trailing ` *`. Custom commands are Markdown files in `.claude/commands/`. The file name is the command name, and `$ARGUMENTS` holds what you type after it.
