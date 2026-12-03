# 10x live-build runbook

## Before the clock

Have Claude Code installed and signed in. Get the kit before the interview, or bring an archive if the VM is offline. Use it only when the interviewer allows it. From the project folder, run one of these:

macOS:

```bash
curl -fsSL https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- .
```

Linux:

```bash
wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- .
```

To refresh, run the same one-liner from the project folder. If you already have a checkout, you can also run `bash setup.sh /path/to/project`. It installs `.claude/commands/`, a project `CLAUDE.md` (merging kit sections if one exists), and `.snapshots/`. It backs up changed command files. It doesn't install packages or edit global Claude settings.

Open Claude Code in the project. Type `/` and check that the three 10x commands are listed. Reopen the session if needed. Note the starting commit with `git rev-parse --short HEAD` so you can review just your changes. Check the project README for its test command. For practice, see [how to set up a sample case](cases/README.md).

## Build

| When | What to do |
|---|---|
| Start | Run `/10x-req <client's brief>`, then `/10x-build`. |
| First pass | The session prints **Explore done** when Explore finishes and there is no absolute blocker. Read **Project in 30 seconds** in `agent-summary.md`: Product, Workflow, Today's task, Inputs, What the code does, Output, What we found, and Code pointers. This is Explore: current behavior, checked examples, and uncertainty, not fixes. To print the report in the session, type `give me the report` (or `show the report` or `report`); the session prints the **Project in 30 seconds** walkthrough exactly as written, then the **Clarification questions** section exactly as written, and nothing else. After the report, or after a Slice N done line, you can ask a follow-up about a field, a rule, a data problem, how the code handles something, or a slice. The session answers from agent-summary.md, and from what Explore already read, in a few plain spoken sentences, and says so if it does not know yet and would need to check. That does not stop or restart the background build. Plan then compares two starting points against the customer decision and writes three slices in `agent-summary.md`. Build rereads Current target before editing and defaults to Slice 1 only when no scope is set. |
| While it runs | Read **## Need your decision** in `agent-summary.md` for the Blocker, Clarification questions, and Assumptions to confirm. Ask only what matters. Record the client's answer with `/10x-req <answer>` and rerun the build if needed. If the session prints `Build blocked:` and a question, ask the interviewer that question, pass the answer with `/10x-req`, and run `/10x-build` so the build resumes. When a slice is verified, the session prints `Slice N done`, for example `Slice 1 done`. You can then ask free-form questions about the slice; answers come from `agent-summary.md`. To change a slice, run `/10x-req` with the change, then `/10x-build`, which restarts the build on the updated target. |
| After a verified result | Only move up if there's time to build and verify the next slice: run `/10x-req build slice 2`, then `/10x-build`. Slice 3 works the same way. |
| Last five minutes before the hard stop | No new edits or long commands. Rehearse the last verified slice using its Demo pitch and reproduction command. |

Use `/10x-build 8` to set an eight-minute cap for one call. Build runs in the background after Plan by default. Use `/10x-build inline` (or `inline 8` or `8 inline`) to build in this session. This session stays free for conversation and `/10x-req` while a background build runs. Check the `agent-summary.md` Trail for progress. The background build should fan out freely to parallel helpers when work can run independently, and should favor speed over token cost. Say your interview hard stop up front. Keep the original records read-only. If you need to start over, `/10x-reset` moves generated work to a snapshot instead of deleting it; it keeps your requirements.

Plan three, build one at a time: **Slice 1** is low effort and low risk, the highest value that can be built and verified safely within the time cap; **Slice 2** is mid effort and mid risk; **Slice 3** is high effort, high risk, and the highest payoff. Rank slices by value for the effort and risk, then choose the method for each slice. Every card starts with what it fixes and ends with what it leaves unresolved. For Value, explain the benefit first, then show the equation on a separate line with the result and unit named on the left. Every verified slice stands on its own. Any slice that uses a model or agent must have a deterministic no-model fallback. Use a model or agent wherever it adds value, and give a one-sentence reason when a higher slice does not use one. Favor the design that shows the most customer value in the demo, even at higher token cost. Agents may use shell, code execution, and file writes inside a scratch workspace or a copy of the data. Writes to original client records or any real external system go through preview, exact human approval, and a validated write on a disposable copy or stub, never live.

### What stays in place

| Behavior | Where to look |
|---|---|
| Per-call cap (1–30 minutes; about 5 by default), hard stop, and separate walkthrough buffer | Intake and clock in `/10x-build` |
| `/10x-build` runs Build in the background after Plan by default; `/10x-build inline` builds in this session; only one background build at a time; a new `/10x-build` stops the running build at the last verified state and starts a fresh build on the latest Current target; fans out freely to helpers for speed; inline fallback if unavailable | Intake and Build in `/10x-build` |
| Product-first tour, checked findings, focused reruns | Explore |
| Three standalone slices with a pass bar, value calculation, and remaining gap; tiers by effort, risk, and value; a deterministic no-model fallback for any model or agent slice; approval-gated writes to original records or real systems | Plan |
| Specific build scope, selected or revised slice, and eval bar from `owner-requirements.md`; no target means Slice 1 | Build and `/10x-req` |
| Narrow before asking; full-sentence assumptions; verify failure and normal paths; preserve the last verified result, the trail, and snapshots | Build |

## Present

1. Say what the customer needed and why you chose this slice.
2. Run the demo. Show one normal example and one realistic exception.
3. Show the pass bar, the verification command, and the actual result.
4. Explain what you left out or couldn't verify, and what you would build next.

Read `agent-summary.md` for the slice board, client-ready assumptions, and demo. Put requirements and corrections in `owner-requirements.md` through `/10x-req`. The agent maintains `agent-rules.md` for business rules, settings, and test evidence.
