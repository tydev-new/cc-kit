---
name: design-alts
description: List a few design alternatives and questions for the interviewer before a decision.
argument-hint: [task]
disable-model-invocation: true
---

You are in plan mode. Do not edit source or write code. Use the Explore notes if they exist: notes/project-overview.md and notes/feature-map.md.

For: $ARGUMENTS

Give 2 or 3 design alternatives, no more. For each one, include:
- A short description of the approach
- Pros and cons
- Assumptions this depends on
- When this would be the wrong choice

Then list 4 to 6 questions to ask the interviewer, only ones that could change the choice. Cover, if relevant:
- Additional resources, including extra data sets or test data
- Constraints we must follow
- What must not change
- What success means for this slice

Recommend one option provisionally and say why, including which answers would change that recommendation. Do not treat it as final. Stop and wait for the interviewer's answers.

Use plain ASCII if a diagram helps, readable in a terminal on a dark background. No Mermaid, no color.
Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.
Keep this short enough to review in a few minutes.
