import { KNOWN_REASONS } from '../config.ts'
import type { Data } from '../loaders/index.ts'
import { isReturnable } from '../policy/finalSale.ts'
import { refundCents } from '../policy/refund.ts'
import { withinWindow } from '../policy/window.ts'
import type { ReturnRow, Verdict } from '../types.ts'

// Decide whether a received return is eligible, and what the refund should be.
export function evaluateReturn(ret: ReturnRow, data: Data): Verdict {
  const reasons: string[] = []
  const order = data.orders.get(ret.orderId)
  if (order === undefined) {
    return { rmaId: ret.rmaId, eligible: false, reasons: ['order_not_found'], refundCents: 0 }
  }
  if (!withinWindow(order, ret)) reasons.push('outside_window')
  if (!isReturnable(data.products.get(ret.sku))) reasons.push('final_sale')
  if (!KNOWN_REASONS.includes(ret.reason)) reasons.push('unknown_reason')
  const eligible = reasons.filter((r) => r !== 'unknown_reason').length === 0
  return { rmaId: ret.rmaId, eligible, reasons, refundCents: eligible ? refundCents(order, ret) : 0 }
}

export function evaluateAll(data: Data): Verdict[] {
  return data.returns.map((r) => evaluateReturn(r, data))
}
