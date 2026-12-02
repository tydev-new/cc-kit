---
description: Record requirements in owner-requirements.md and prepend an entry to agent-summary.md. A first call with only the client's prompt records it as the goal. Slice and eval-bar lines replace Current target. Other lines go under Notes. Does not build.
argument-hint: [text to record, or leave empty]
disable-model-invocation: true
---
Record requirements in owner-requirements.md. Do not build. The only other file you may change is agent-summary.md, where you prepend one entry. Follow CLAUDE.md for the trail, the board, and the cards.
owner-requirements.md has four sections, in this order: ## Current target, ## Target history, ## Task, and ## Notes. /10x-req is the only way to change the slice or the eval bar. A Notes line does not move the target. Never put client answers or business rules in Current target.
0. First list the folder (ls). Read owner-requirements.md and agent-summary.md only if they appear in the list. Never run cat on a file that is not listed. If a command is refused for permissions, say so in Needs you now (for example: type /sandbox first) and stop. Do not retry.
1. If owner-requirements.md is not in the list, create it with the four headings above, Current target first. If agent-summary.md is missing, create it with ## Slice board and ## Trail, as in CLAUDE.md.
2. If this text is not empty, it is what to record: $ARGUMENTS
   - If it is about which slice to build or about the eval bar (for example, "build slice 3"), replace ## Current target with that new target, and move the old Current target, if any, to the top of ## Target history as one short line with the current time.
   - If the Task section is empty, put the text under Task as the goal. A first call with only the client's prompt is enough. You do not need answers yet.
   - Otherwise add it as one short plain line at the end of Notes (newest last).
3. If that text is empty, scan this chat since my last /10x-req (or the whole chat if there was none):
   - If the Task section is empty, fill it from the interview prompt found in the chat.
   - If I named a new slice or eval bar, update Current target as in step 2.
   - Find the client answers, business rules, and corrections I stated. Add each as one short plain line at the end of Notes, newest last. Skip anything already in the file, and skip anything that came from you, the data, or a file instead of from me. Do not put those in Current target.
4. Never edit or delete an old Notes or Task line. A later Notes line wins. Current target is replaced in place, and the old target is kept only in Target history.
5. Prepend one entry to agent-summary.md, using the shape in CLAUDE.md. If you added nothing, still prepend an entry that says so.
