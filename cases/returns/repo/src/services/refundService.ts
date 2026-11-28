import type { Data } from '../loaders/index.ts'
import { parseMoney } from '../lib/money.ts'

// Total the refunds the warehouse system says were issued.
export function totalRefunded(data: Data): number {
  return data.returns.reduce((sum, r) => sum + parseMoney(r.refundAmount), 0)
}
