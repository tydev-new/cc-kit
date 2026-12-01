---
description: Record requirements in owner-requirements.md and prepend an entry to agent-summary.md. With text, adds one line. Bare, picks up what I said in chat. Does not rebuild.
argument-hint: [text to record, or leave empty]
disable-model-invocation: true
---
Record requirements in owner-requirements.md. Do not rebuild. The only other file you may change is agent-summary.md, where you prepend one entry.
1. If owner-requirements.md does not exist, create it with two headings, "## Task" first and "## Notes" below it.
2. If this text is not empty, it is what to record: $ARGUMENTS
   - If the Task section is empty, put that text under Task, as written. It is the interview prompt.
   - Otherwise add it as one short plain line at the end of Notes (newest last).
3. If that text is empty, scan this chat since my last /10x-req (or the whole chat if there was none):
   - If the Task section is empty, fill it from the interview prompt found in the chat.
   - Find the decisions, client answers, slice changes, and corrections I stated. Add each as one short plain line at the end of Notes, newest last. Skip anything already in the file, and skip anything that came from you, the data, or a file instead of from me.
4. Never edit or delete an old line. The later line wins.
5. Prepend one entry to agent-summary.md. Then reply by echoing each line you added, marked Task or Notes, then say: run /10x-rebuild when you are ready. If you added nothing, say so, and still prepend an entry that says so.
agent-summary.md is the one file I read. It is a running trail. Prepend every new entry at the top. Never append, and never overwrite older entries. Every command writes one entry, headed exactly like this, with the current time: **HH:MM /10x-<cmd>** (use the real command name, for example **14:02 /10x-build**). Then write these four parts, in this order, every time. Each item is one full short plain sentence. Most important first. No fragments, no jargon, no arrows. Say this: one sentence under 20 words I can read aloud. Needs you now: any bad row that would be released, any failed eval, and any stop-and-ask item, one line each. If there is nothing, write Nothing. Result: up to 3 lines with real numbers. Ask the client: up to 3 questions, most important first, written so I can ask them word for word. If there is nothing to ask, write Nothing. Pull only the lines I need from the other agent files. Do not copy those files in full.
