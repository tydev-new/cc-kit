# Interview runbook

Our practice plan for the hour, not Ode's official schedule. The pre-read is one hour: a significant feature in about 40 minutes, then the final 10 minutes to explain. Most of the score is the explanation. You own the clock, the slice, and when to stop.

Use this as a checklist during the interview. Slide the minute marks if the intro runs long, but still stop coding with about four minutes before you have to talk. The stage docs still hold the command details.

## Setup (before 0, or 0 to 2 if needed)

- [ ] tmux, two panes, start Claude
- Don't spend long here

## Explore (0 to 10)

- [ ] Stay out of plan mode, so notes files can be written
- [ ] `/explore-overview`
- [ ] In the other pane, look at the records yourself (`head`, `less -N`, or a quick count). Note bad or surprising cases
- [ ] Once the overview names the test command, start a baseline run in the other pane. If the suite looks heavy, wait until `/explore-slice` has named the tests that already touch this slice, then run only those. Do not have the Explore commands run the full suite themselves
- [ ] `/explore-slice`
- [ ] Confirm the constraints-and-resources list in `notes/project-overview.md` with the interviewer. Ask only whether you missed a hard constraint, not for them to list everything
- [ ] Once you have the records path, lock it with `bash ~/cc-kit/lock-records.sh <path>`. If the records are a database file, copy them to `/tmp` instead of locking in place
- [ ] Ask the interviewer the feature questions in `notes/feature-map.md`. Paste answers and update the notes only if the slice, files, I/O, or a hard constraint changes. Keep this Q&A to a minute or two
- Leave by minute 10 even if the map is still thin

## Design (10 to 20)

- [ ] Enter plan mode. Open the plan under `~/.claude/plans/` in the other pane
- [ ] If the baseline is not already running, start it now and let Design continue. Do not wait for a long suite to finish before you leave Design
- [ ] `/design-alts`. It should start from the confirmed constraints-and-resources list. Ask only remaining questions that would still change the choice. If the answers change the pick, run `/design-decide`; otherwise skip it and go to `/design-plan`
- [ ] `/design-plan` for the chosen approach. At the top it should say, in this order: it covers the feature, it respects the confirmed constraints, and it is the simplest option. It should also use the exact test command and slice-related tests from Explore, and treat already-failing baseline tests as known, not as work for this slice, unless they block you or the interviewer wants them fixed
- [ ] Read those three points and agree the verification checks with the interviewer. If a point is wrong, shrink or fix the plan first, then approve
- Leave by minute 20 with a thin approved plan. A prettier plan is not worth a late build or a rushed talk
- An independent design-review subagent is not the default. Spend extra time on a review only if the plan still feels shaky and you have a few minutes left

## Build and test (20 to 36)

- [ ] Leave plan mode. Switch to auto, or accept-edits if you want more control over shell commands. Do not use bypass, and do not use sandbox-plus-bypass
- [ ] `/build-slice`. Open `notes/verify-results.md` in the other pane
- [ ] Review the check-to-case mapping while it builds. Esc if the mapping is wrong, a check is uncovered, extra cases creep in, the work goes out of scope, tests get weakened, or records or sample data are edited without the plan. Then fix the mapping and only redo the affected tests and code
- [ ] When the agreed checks pass, check the commit and the evidence. If existing tests were already failing at the baseline, those should be recorded, not fixed unless they blocked this slice
- Stop coding by minute 36
- Do not write a separate test-plan document

## Prepare (36 to 40)

- [ ] If you still have a few minutes before you must start `/explain`, run `/diff`, then `/code-review low` on the change. If you are tight, skip the review and go to `/explain`. Never use `/code-review ultra`. Claude should not run these itself. Only fold a finding back into the code if it is a clear, in-scope bug and you still have time; otherwise mention it as a risk or a next step
- [ ] `/explain`
- [ ] Skim `notes/explain.md` and drop any claim you cannot defend
- [ ] Pick the demo command and run it once so the output is on screen

## Present (40 to 50)

- [ ] You talk. Claude stays quiet unless you ask
- Do not read the code line by line
- Nothing may leave the VM

## If you are behind

Cut Design questions to the ones that would change the choice, skip `/design-decide` if the pick is already clear, and skip the optional review. Never steal time from `/explain` and the talk.

## Mode and tools

This is a scored, attended session, so don't set it and walk away. Use auto, or accept-edits; never bypass or sandbox-plus-bypass.

Use the built-in Explore agent from the Explore commands, then let the main session write the notes files. Use built-in plan mode for Design. After the build, if the checklist above says yes, use built-in `/diff` and `/code-review low`. Do not define custom Explore, Plan, or review agents. `/explain` stays in the main session so it can see the interviewer Q&A.
