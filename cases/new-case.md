# Asking for more cases

Cases are made to order, so each one matches what you want to practice. To request one, send this to the assistant (fill in what you care about, skip what you don't):

```
New practice case for cc-kit/cases/.

Domain:            (healthcare, financial services, retail, logistics, insurance, ...)
Stack:             (Python, TypeScript/Node, SQL, Go, Java, ...)
What I want to practice:   (judgement under a vague brief, messy data, an unfamiliar framework,
                            a bigger codebase, a harder explanation, ...)
Difficulty:        (same as the others / harder data / harder code / smaller)
Anything to avoid: (a domain I know too well, a stack I don't want, ...)
```

What every case will have, so you know what to expect:

- `repo/`: a realistic small company codebase (about 15 to 40 source files), an existing feature to copy patterns from, passing tests, and a README with run and test commands. No network or installs needed.
- `repo/records/`: many synthetic records (CSV, JSON or SQLite) from a fixed random seed, with hidden problems and more than one possible direction, so choosing matters.
- `CUSTOMER.md`: a loose one-paragraph vision in the customer's voice.
- `.customer-answers.md`: the customer's answers to likely questions, with a warning to read it only when asking.
- `RUBRIC.md`: criteria for judgement, design and ownership, and a checklist for the 11-minute present. No solution.
- No solution code, no real people or health data.

Ideas that fit these domains: medical coding (ICD and CPT audit), claims denials and appeals, prior authorization, lending or card disputes, fraud alerts, insurance claims, retail pricing and promotions, inventory and replenishment, subscriptions and churn.
