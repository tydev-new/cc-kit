import type { Order, ReturnRow } from '../types.ts'

// Refund for a return row: units returned times the unit price on the order line.
export function refundCents(order: Order, ret: ReturnRow): number {
  const line = order.lines.find((l) => l.lineId === ret.lineId)
  if (line === undefined) return 0
  return line.unitPriceCents * ret.qty
}
