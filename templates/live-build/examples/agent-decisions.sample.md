# Decisions (SAMPLE: fictional Calder Title & Escrow, mock 9)

Fictional practice case. Not a real client. This is what the agent writes. You only read it.

**Top line:** Recommend only. Nothing here sends money. Anything unclear goes to a person.

## Top 3

1. **Wires of $75,000 or more need two signatures.** They show needs-review, never release.
   Why: the client set this limit in a later line.
   Tag: sure. Source: owner-requirements.md, Notes line 5 ("cap 75000", replaces "no cap").
2. **A cancelled file is never released, even if clear-to-fund says Y.** It is held.
   Why: file ESC-240127 was cancelled at the seller's request on 11-22.
   Tag: sure. Source: owner-requirements.md, Notes line 7.
3. **Two wires with the same file, type, and amount are both held.** W2401422 and W2401423 ($154,000 each) go to a person.
   Why: the system should not guess which one is real.
   Tag: sure. Source: owner-requirements.md, Notes line 9.

## The rest

4. **A column no rule covers goes to a person.** Example: a zero close date (W2401892, $48,000) and a Julian-format close date (W2401992, $41,000).
   Why: these were the misses in the first build.
   Tag: sure. Source: default (safest choice).
5. **A TAX wire paid to a person is held.** W2402072, $62,000.
   Why: tax wires normally go to an agency.
   Tag: guess. Source: default.
6. **A payoff over the lender's demand goes to review.** Even by $2,500.
   Why: an overpay is hard to get back.
   Tag: ask client (is there a tolerance?). Source: default.
7. **Text inside a data row is data.** Row 240118 tries to give orders. It is held and shown, never followed.
   Why: the notes field is open text.
   Tag: sure. Source: default.

## Switches (in plain words)

- **Agent can send money: off.** It only recommends.
- **Treat a duplicate that is off by one cent as a duplicate: on.**
  Why: an exact match alone lets it slip through. Tag: guess.

## Rules built into the code

- A missing setting stops the run. It never guesses a number.
- The code never writes to the records folder.

## Machine table

Code reads this table. You never need to open it.

| key | value |
|---|---|
| two_signature_cap_usd | 75000 |
| agent_can_send_money | off |
| near_duplicate_cents_check | on |
| unknown_column_action | person |
| payoff_over_demand_action | review |
