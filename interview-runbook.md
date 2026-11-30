# Interview runbook

Your checklist for the hour. Keep this on your computer. The stage docs have the command text to install.

A slice is the one feature you will actually build and demo.

Timeline: 0-2 setup | 2-6 overview and pick | 6-8 slice map | 8-10 questions | 10-18 plan | 18-35 build | 35-40 explain and demo | 40-50 talk

Always stop coding at least 5 minutes before you have to talk.

## Setup (before 0, or 0 to 2)

- [ ] tmux, two panes. Start Claude in the repo folder
- [ ] wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash
  No internet on the VM: paste setup.sh into the shell instead.
- [ ] echo notes/ >> .git/info/exclude
  If there is no .git folder, git init and make a baseline commit first.
- [ ] git rev-parse --short HEAD
- [ ] claude --version
  Shift+Tab should show auto mode. If not, use accept-edits.
  Type / and confirm the kit commands and /code-review are listed. If /code-review is missing, skip review later.

## Explore (0 to 10)

Stay out of plan mode.

- [ ] /explore-overview <the customer request>
- [ ] Look at the records in the other pane. Note anything bad or surprising.
- [ ] Optional: chmod -R a-w <path>
  To undo: chmod -R u+w <path>
  Skip a database file; copy that to /tmp instead.
- [ ] Pick the slice about 2 minutes after the overview lands, no later than minute 7. Say: I'm building X because Y, not Z. Any hard constraint I've missed?
- [ ] /explore-slice <the slice>
- [ ] Start a baseline in the other pane once you have the test command. If the suite is heavy, run only the tests /explore-slice names.
- [8] Ask at most 4 questions from notes/feature-map.md (feature details only).
- [ ] Paste an answer only if it changes the slice, files, I/O, or a constraint. No answer: say your assumption. If an answer kills the slice, switch to the runner-up.

STOP: Leave by minute 10 even if the map is thin.

## Design (10 to 18)

- [ ] Plan mode (Shift+Tab). Open ~/.claude/plans/ in the other pane.
- [ ] /design-plan <the slice>
- [ ] Read the three checks: covers the feature, respects the constraints, simplest option. Shrink or fix first if one is wrong.
- [ ] If the plan lists an open question with a default, you decide whether to ask it.
- [ ] Say the verification checks aloud. Don't ask for sign-off.

STOP: Approve by minute 18.

## Build and test (18 to 35)

- [ ] Approve into auto mode, or accept-edits. Never bypass.
- [ ] /build-slice
  Open notes/verify-results.md in the other pane.
- [ ] Check the test map while it builds. Esc if a check is uncovered, scope creeps, tests get weakened, or records are edited.
- [ ] Narrate each design decision in one sentence.
- [ ] Confirm the two commits with git log --oneline
- [ ] If you are ahead and the last check has passed by about minute 31: /diff, then /code-review low. Never /code-review ultra. Fix one only if it is a clear, in-scope bug and you have time.

STOP: Stop coding by minute 35, finished or not.

## Prepare (35 to 40)

- [ ] /explain
  Open notes/explain.md in the other pane.
- [ ] Drop any claim you cannot defend. Run the demo once.
- [ ] After /explain, review findings are talking points only. Do not start a new fix.

## Present (40 to 50)

- [ ] You talk. Claude stays quiet unless you ask.
- Need and slice 1; why this and not the others 3; what you built and the demo 2.5; risks 1.5; next steps 1; questions 1.

## If you are behind

- Overview not back by 5: pick from what you have.
- Plan not approved by 18: approve the thin version.
- First check not passing by 28: cut to that one check.
- Minute 35: stop.
- Cut questions to 2. Skip the optional review. Never take time from /explain and the talk.
