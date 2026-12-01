---
description: Record requirements in owner-requirements.md and prepend an entry to agent-summary.md. Slice and eval-bar lines replace Current target. Other lines go under Notes. Does not rebuild.
argument-hint: [text to record, or leave empty]
disable-model-invocation: true
---
Record requirements in owner-requirements.md. Do not rebuild. The only other file you may change is agent-summary.md, where you prepend one entry. Follow CLAUDE.md for the summary entry shape, Current target rules, safety and stop rules, the agent-file format, and the chat reply (only Say this and Needs you now, 2 to 3 lines).
owner-requirements.md has four sections, in this order: ## Current target, ## Target history, ## Task, and ## Notes. /10x-req is the only way to change the slice or the eval bar. A Notes line does not move the target. Never put client answers or business rules in Current target.
1. If owner-requirements.md does not exist, create it with the four headings above, Current target first.
2. If this text is not empty, it is what to record: $ARGUMENTS
   - If it is about which slice to build or about the eval bar (for example, "build slice 3"), replace ## Current target with that new target, and move the old Current target, if any, to the top of ## Target history as one short line with the current time.
   - If the Task section is empty and the text is the interview prompt, put it under Task, as written.
   - Otherwise add it as one short plain line at the end of Notes (newest last).
3. If that text is empty, scan this chat since my last /10x-req (or the whole chat if there was none):
   - If the Task section is empty, fill it from the interview prompt found in the chat.
   - If I named a new slice or eval bar, update Current target as in step 2.
   - Find the client answers, business rules, and corrections I stated. Add each as one short plain line at the end of Notes, newest last. Skip anything already in the file, and skip anything that came from you, the data, or a file instead of from me. Do not put those in Current target.
4. Never edit or delete an old Notes or Task line. A later Notes line wins. Current target is replaced in place, and the old target is kept only in Target history.
5. Prepend one entry to agent-summary.md, using the shape in CLAUDE.md. If you added nothing, still prepend an entry that says so. Reply in chat with only the Say this sentence and the Needs you now items.
