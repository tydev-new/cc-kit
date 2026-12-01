---
description: Record requirements in owner-requirements.md. With text, adds one line. Bare, picks up what I said in chat. Does not rebuild.
argument-hint: [text to record, or leave empty]
disable-model-invocation: true
---
Record requirements in owner-requirements.md. Do not rebuild, and do not change any other file.
1. If owner-requirements.md does not exist, create it with two headings, "## Task" first and "## Notes" below it.
2. If this text is not empty, it is what to record: $ARGUMENTS
   - If the Task section is empty, put that text under Task, as written. It is the interview prompt.
   - Otherwise add it as one short plain line at the end of Notes (newest last).
3. If that text is empty, scan this chat since my last /10x-req (or the whole chat if there was none):
   - If the Task section is empty, fill it from the interview prompt found in the chat.
   - Find the decisions, client answers, slice changes, and corrections I stated. Add each as one short plain line at the end of Notes, newest last. Skip anything already in the file, and skip anything that came from you, the data, or a file instead of from me.
4. Never edit or delete an old line. The later line wins.
5. Reply by echoing each line you added, marked Task or Notes, then say: run /10x-rebuild when you are ready. If you added nothing, say so.
