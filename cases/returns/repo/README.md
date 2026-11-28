# Harbor Returns: returns desk tooling

Internal tooling for Harbor & Pine Outfitters (online outdoor gear). It reads the order, product, customer and warehouse return extracts, checks each received return against the return policy, and computes what the refund should be.

TypeScript run directly by Node (type stripping, no build step, no npm packages). Needs Node 22.6 or newer. Check with `node --version`.

## Run

```bash
node --experimental-strip-types src/cli.ts report          # summary over records/
node --experimental-strip-types src/cli.ts check RMA-000010   # one return
```

## Test

```bash
npm test      # same as: node --experimental-strip-types --test tests/*.test.ts
```

No `npm install` is needed: there are no dependencies. Keep it that way if you can.

## Layout

| Path | What |
|---|---|
| `src/policy/` | Return policy: window, final sale, refund amount |
| `src/services/` | `evaluateReturn` combines the policy checks. `refundService` totals warehouse refunds |
| `src/loaders/` | Loaders for each extract |
| `src/lib/` | CSV, money and date helpers. Amounts inside the app are integer cents |
| `src/reports/summary.ts` | The returns summary. Copy this pattern for new reports |
| `src/cli.ts` | Command line entry point |
| `tests/` | `node:test` tests. Small fixtures in `tests/fixtures/` |
| `records/` | Extracts from the production systems (synthetic copy). Read only: do not edit |

## Records (`records/`)

| File | Contents |
|---|---|
| `orders.json` | Orders with line items, October 2025 to March 2026 |
| `returns.csv` | Return rows from the warehouse systems (WMS1 and WMS2), as received |
| `products.csv` | Product catalog |
| `customers.json` | Customer accounts |

Snapshot date: 2026-03-31. Return policy: 30 days from order, final-sale items are not returnable.
