// Returns summary: counts and refund totals by reason and by category.
// Pattern for reports: a pure function from data (and verdicts) to a string. The CLI prints it.
import type { Data } from '../loaders/index.ts'
import { formatMoney } from '../lib/money.ts'
import { totalRefunded } from '../services/refundService.ts'
import type { Verdict } from '../types.ts'

export function summarize(data: Data, verdicts: Verdict[]): string {
  const byReason = new Map<string, { n: number; cents: number }>()
  const byCategory = new Map<string, { n: number; cents: number }>()
  const verdictByRma = new Map(verdicts.map((v) => [v.rmaId, v]))
  for (const r of data.returns) {
    const v = verdictByRma.get(r.rmaId)
    const cents = v ? v.refundCents : 0
    const a = byReason.get(r.reason) ?? { n: 0, cents: 0 }
    a.n++
    a.cents += cents
    byReason.set(r.reason, a)
    const cat = data.products.get(r.sku)?.category ?? 'unknown'
    const b = byCategory.get(cat) ?? { n: 0, cents: 0 }
    b.n++
    b.cents += cents
    byCategory.set(cat, b)
  }
  const eligible = verdicts.filter((v) => v.eligible).length
  const lines: string[] = []
  lines.push('Returns summary')
  lines.push('===============')
  lines.push(`Return rows: ${data.returns.length}`)
  lines.push(`Eligible: ${eligible}  Not eligible: ${verdicts.length - eligible}`)
  lines.push(`Refunded per warehouse system: ${formatMoney(totalRefunded(data))}`)
  lines.push('')
  lines.push('By reason (rows, computed refund)')
  for (const [k, v] of [...byReason.entries()].sort((x, y) => y[1].n - x[1].n).slice(0, 8)) {
    lines.push(`  ${k.padEnd(16)} ${String(v.n).padStart(5)}  ${formatMoney(v.cents)}`)
  }
  lines.push('')
  lines.push('By category (rows, computed refund)')
  for (const [k, v] of [...byCategory.entries()].sort()) {
    lines.push(`  ${k.padEnd(16)} ${String(v.n).padStart(5)}  ${formatMoney(v.cents)}`)
  }
  return lines.join('\n')
}
