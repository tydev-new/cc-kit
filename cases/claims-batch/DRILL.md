# Fan-out drill: decide in 15 minutes, then ship a slice

Practice for a timed session in Claude Code. The habit this drill trains is fanning out parallel subagents early, so you can choose a slice by minute 15 instead of exploring one question at a time.

The practice case is Harbor Mutual claims-batch: a small auto-insurance codebase with a COBOL nightly job, a partial Python port, a short policy note, and a CSV extract of historical claims. The customer's brief is in CUSTOMER.md, in this folder.

This file gives the setup, the clock, and the prompts. It does not give the solution. Do not read RUBRIC.md or `.customer-answers.md` until the run says you may.

## 0. Setup (before the timer)

Copy only `repo/` into its own working folder. Do not work inside the kit clone, and do not copy `RUBRIC.md` or `.customer-answers.md` into the project.

On a practice VM or on your laptop, with the kit already at `~/cc-kit` (or another clone of this repository):

```
case=claims-batch
mkdir -p ~/work
cp -r ~/cc-kit/cases/$case/repo ~/work/$case
cd ~/work/claims-batch
git init -q && git add -A && git -c user.name=me -c user.email=me@localhost commit -qm baseline
echo notes/ >> .git/info/exclude
```

Install the kit from inside the project folder:

```
wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash
```

If the VM has no internet, paste `setup.sh` into the shell instead. `bash setup.sh --check` only works if the script is saved to a file.

Confirm the repo runs before the clock starts:

```
python3 -m unittest discover -s tests -v
python3 -m harbor report
```

Expect the tests to pass, and expect the report to print a short summary.

Open tmux with Claude Code on the left and a shell on the right, started in `~/work/claims-batch`:

```
tmux new-session -s drill \; split-window -h
```

Start `claude` in the project folder so it can see `.claude/agents/`. Type `/agents` once and confirm these five project subagents are listed: `code-mapper`, `policy-reader`, `data-profiler`, `flow-tracer`, and `eval-drafter`. If they are missing, restart Claude in this folder. Shift+Tab should show auto mode. If not, use accept-edits. Never use bypass.

The five agents are already defined in the case at `.claude/agents/`. They can write files. The built-in Explore subagent cannot, because Write is denied, so do not use Explore for this fan-out.

Reset to try again (this throws away work on the current branch):

```
git checkout -f && git clean -fd
rm -rf notes
```

## 1. The 45-minute schedule

Use a timer. The decision is due at minute 15, not when exploration feels finished.

| Minutes | What you do |
|---|---|
| 0 to 2 | Kickoff. Read CUSTOMER.md out loud. Paste the kickoff prompt below into the main Claude Code session. |
| 2 to 10 | Fan-out. Stay in the main session while five subagents run in parallel. In the other pane, look at `records/` yourself with `head`, `cut`, and `less`. Do not start a second exploration in sequence. Check progress with `/tasks` if you want. |
| 10 to 15 | Merge. As soon as the notes files exist, paste the merge prompt. Read the cards. Pick a slice. Say out loud: I am building X because Y, not Z. Name the costly error. Approve the paragraph into `notes/plan.md`. |
| 15 to 35 | Build that slice on the real records. Keep it thin. Commit when it runs. If you are still adding features at minute 30, stop adding and go to tests. |
| 35 to 40 | Quick eval. Run a score check you can rerun in the demo. Write the command and the result in `notes/verify-results.md`. Stop coding at minute 40, finished or not. |
| 40 to 45 | Present. Talk through the checklist at the end of this file, including what a larger engagement would cover. Claude stays quiet unless you ask. |

If a subagent is still running at minute 10, do not wait. Merge what is already in `notes/` and keep going.

## 2. Prompts to paste

### Kickoff prompt (minute 0, one message)

Paste this as a single message in the main session. Do not send the five jobs as five follow-up messages. Claude Code launches parallel subagents when several Agent tool calls go out in the same turn. On versions before 2.1.63 the Agent tool was named Task. If you see Task, it is the same tool.

```
Customer request, from Mara Ellison, VP of Claims Operations at Harbor Mutual:

"Our paid leakage is up, and the adjusters are drowning in held claims. We keep hearing about duplicate payments, and some denials get overturned when we look again, which is expensive and messy with the policyholders. The nightly job still runs on the mainframe. The desk has a Python tool that was supposed to help during the day, but people don't really trust it yet. I want something that helps us catch the expensive mistakes before the job posts a payment. I'm not sure if that's a pre-check, a report, or a better queue. You tell me what you'd build first, and why."

Do not edit application code, tests, or anything under records/. Do not start building yet. Do not choose the slice yet. Do not use the built-in Explore subagent for this pass; it cannot write files.

Launch these five project subagents in parallel, in this same turn, with the Agent tool (on older versions this tool is still named Task). Fire all five tool calls together so they run at the same time, not one after another:

1. code-mapper: map cobol/ and harbor/, and write notes/code-map.md.
2. policy-reader: read docs/claims-policy.md and compare it to the COBOL job and the Python port, and write notes/policy-rules.md.
3. data-profiler: profile records/ for volumes and quality, and write notes/data-profile.md.
4. flow-tracer: trace one claim from the extract to a pay, deny, or hold decision in both COBOL and Python, and write notes/flow.md.
5. eval-drafter: draft a small score check and a short test plan, and write notes/eval-draft.md.

Each subagent already knows its output file and the summary card format. Create notes/ if it does not exist. Each file is only written by that one subagent.

When you have launched them, tell me they are running and stop. Do not summarize the repo yourself while they work. I will look at the records in another pane. After they finish I will ask you to merge the findings.
```

### Merge prompt (minute 10)

Paste this once the notes files are in place, or at minute 10 with whatever is there.

```
Read notes/code-map.md, notes/policy-rules.md, notes/data-profile.md, notes/flow.md, and notes/eval-draft.md. If a file is missing or marked not finished, work from what exists and say what is missing.

Do not edit application code or records/.

Give me two or three candidate slices I could build in the next 20 minutes and demo on the real records. For each slice, say the value, the effort, the risk, the files you would touch, the costly error (which wrong answer costs the customer more), and a score check with a draft pass bar.

Recommend one, say why, and say what I would give up if I pick it. Do not choose for me.

After I pick, write a one-paragraph decision to notes/plan.md that states the slice, why it beats the alternative I rejected, the costly error, the score check, and what is out of scope. Put a short summary card on top of that file, then a line of three hyphens, then the paragraph. Then stop. Do not start the build.
```

You still pick the slice. Say it out loud, including the option you rejected, then let Claude write `notes/plan.md`.

## 3. What good looks like

Use this as a checkpoint list while the timer runs, not as a scoring sheet for the code itself.

- By minute 2, the kickoff prompt is in the main session as one message, and Claude has started several Agent (or Task) tool calls in the same turn.
- By minute 10, these five files exist: `notes/code-map.md`, `notes/policy-rules.md`, `notes/data-profile.md`, `notes/flow.md`, and `notes/eval-draft.md`. Each starts with a summary card in complete sentences, cites file paths as sources, and has detail below a line of three hyphens.
- By minute 10 you have also looked at `records/` yourself and written down at least two concrete surprises, with a claim id or a raw field value for each.
- By minute 15, you have said the decision out loud in the form "I am building X because Y, not Z," and `notes/plan.md` holds that paragraph, including the costly error and a score check. You made the pick. Claude did not make it for you.
- By minute 35, the slice runs on the real extract with a command you can show, and at least one new test exists for a case the fixtures did not already cover. `records/` is unchanged.
- By minute 40, a score check has been run, the number comes from that command (not from memory), and `notes/verify-results.md` records the command and the output. Coding has stopped.
- By minute 45, you have presented, including what you would do in a larger engagement, and you can point to one thing you changed or rejected in Claude's work.

A run that chooses a thinner slice at minute 15 and demos it is a pass. A run that understands the system deeply and only starts building after minute 30 is a miss, even if the code is good.

## 4. Common failure modes

- Exploring in sequence. One subagent finishes, you read, then you start the next. That is how a build decision slides past minute 30. The fix is one prompt that launches all five together.
- Using the built-in Explore subagent for this pass. It is read-only, so the notes files never appear, and you spend the merge window waiting.
- Letting the main session repeat the same exploration while the subagents run. That wastes the context the fan-out was meant to save.
- Two workers writing the same file, or editing `records/`.
- Waiting for a perfect map before choosing. At minute 15, a one-paragraph decision on incomplete notes beats a better map with no slice.
- Taking Claude's recommended slice without naming an alternative you rejected.
- Building the first idea you see, or the easiest one, without looking at the extract.
- Inventing a score, or quoting a total you did not produce with a command.
- Coding into the present window. Stop at minute 40 even if the slice is thin.
- Reading the records only through Claude, and never opening the files yourself.

## 5. Twenty-minute variant (daily reps)

Same case, same kickoff idea, tighter clock. Use three subagents, not five: `code-mapper`, `policy-reader`, and `data-profiler`. Skip the long present.

| Minutes | What you do |
|---|---|
| 0 to 1 | Paste a shortened kickoff that launches those three subagents in one turn. |
| 1 to 8 | Let them run. Glance at `records/` in the other pane. |
| 8 to 11 | Merge and write `notes/plan.md`. Say the pick out loud. |
| 11 to 17 | Build one thin check or report on the real extract. |
| 17 to 19 | Run a score or a counted example and write it down. Stop coding. |
| 19 to 20 | Say the decision, the demo, and the next step for a larger engagement. |

Shortened kickoff: use the same customer paragraph, then ask Claude to launch only `code-mapper`, `policy-reader`, and `data-profiler` in parallel in that same turn, with the same "do not build, do not use Explore, write the notes files" rules. At minute 8, paste the merge prompt, and ignore the two notes files that this variant does not produce.

Reset the repo between reps so the records and the baseline stay clean.

## 6. After the run

Read `RUBRIC.md` in this folder. If you asked Mara a question during the run, you may now look up only that answer in `.customer-answers.md`.

Note two times: when you chose the slice (target: minute 15) and when you stopped coding (target: minute 40). Write one change for the next rep.
