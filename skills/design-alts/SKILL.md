---
name: design-alts
description: List a few design alternatives and questions for the interviewer before a decision.
argument-hint: [task]
disable-model-invocation: true
---

You are in plan mode. Do not edit source or write code. Use the Explore notes if they exist: notes/project-overview.md and notes/feature-map.md. Start from the confirmed constraints-and-resources list and the feature already chosen. Treat those as given. Do not re-ask them.

For: $ARGUMENTS

Give 2 or 3 design alternatives, no more. For each one, include:
- A short description of the approach
- Pros and cons, including how it fits the confirmed constraints and resources
- Assumptions this depends on
- When this would be the wrong choice

Then list only remaining questions that could still change the choice, as few as possible. Zero is fine if Explore already settled the choice. Do not repeat questions or facts already answered in the Explore notes. Cover, only if still unsettled:
- Additional resources, including extra data sets or test data
- A constraint that is still ambiguous, or what must not change
- What success means for this slice

Recommend one option provisionally and say why, including which answers would change that recommendation. Do not treat it as final. Stop and wait if there are remaining questions; if there are none, say so and stop.

Use plain ASCII if a diagram helps, readable in a terminal on a dark background. No Mermaid, no color.
Cite a file path for every claim. If you cannot find something, say so. Do not invent files, types, or fields.
Keep this short enough to review in a few minutes.
