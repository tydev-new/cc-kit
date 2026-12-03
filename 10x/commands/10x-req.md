---
description: Record requirements in owner-requirements.md and prepend an entry to agent-summary.md. A first call with only the client's prompt records it as the goal. Explicit build scopes, slice selections or revisions, and eval bars update Current target. Other lines go under Notes. Does not build.
argument-hint: [text to record, or leave empty]
disable-model-invocation: true
---
Record requirements in owner-requirements.md. Do not build. The only other file you may change is agent-summary.md, where you rewrite ## Now and ## Needs you and prepend one Trail entry. Read and follow `.claude/10x-schema.md` when you write owner-requirements.md or agent-summary.md.
/10x-req is the only way to set or change the build scope, slice definition or selection, or eval bar. A Notes line does not move the target. Never put client answers or business rules in Current target.
0. First list the folder (ls). Read owner-requirements.md and agent-summary.md only if they appear in the list. Never run cat on a file that is not listed. If a command is refused for permissions, say so in Needs you now (for example: type /sandbox first) and stop. Do not retry.
1. If owner-requirements.md is not in the list, create it with the required headings in `.claude/10x-schema.md`, Current target first. If agent-summary.md is missing, create it with the required headings in `.claude/10x-schema.md`.
2. If this text is not empty, it is what to record: $ARGUMENTS
   - If the Task section is empty and the text includes the client's brief, record the goal under Task. A first call with only the brief is enough; do not mistake an ordinary request in the brief for a slice selection.
   - Otherwise, if I explicitly direct a build, choose a slice, revise a slice's scope, or change an eval bar, update Current target. Examples: "build only the Returns CSV without refund totals", "build slice 3", "revise slice 1 to rank by count", "eval bar: account for every row". Keep one active target. A bar-only update keeps an existing build scope; a new scope replaces incompatible old scope or bar. Move the previous Current target to the top of Target history as one short line with the current time. Keep ordinary client answers or corrections under Notes even if they affect the work.
   - Otherwise add it as one short plain line at the end of Notes (newest last).
3. If that text is empty, scan this chat since my last /10x-req (or the whole chat if there was none):
   - If the Task section is empty, fill it from the interview prompt found in the chat.
   - If I explicitly set a build scope, selected or revised a slice, or changed an eval bar, update Current target as in step 2.
   - Find the client answers, business rules, and corrections I stated. Add each as one short plain line at the end of Notes, newest last. Skip anything already in the file, and skip anything that came from you, the data, or a file instead of from me. Do not put those in Current target.
4. Never edit or delete an old Notes or Task line. A later Notes line wins. Current target is replaced in place, and the old target is kept only in Target history.
5. Rewrite ## Now and ## Needs you in agent-summary.md to the current state, and prepend one entry under ## Trail, using the shapes in `.claude/10x-schema.md`. If the file was missing, create it with the required headings first. If you added nothing, still rewrite those sections and prepend an entry that says so.
