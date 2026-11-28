import { readFileSync } from 'node:fs'
import path from 'node:path'
import type { Currency, Order } from '../types.ts'

export function loadOrders(dir: string): Map<string, Order> {
  const raw = JSON.parse(readFileSync(path.join(dir, 'orders.json'), 'utf8')) as any[]
  const out = new Map<string, Order>()
  for (const o of raw) {
    out.set(o.order_id, {
      orderId: o.order_id,
      customerId: o.customer_id ?? null,
      email: o.email,
      placedAt: o.placed_at,
      currency: o.currency as Currency,
      discountCode: o.discount_code ?? null,
      discountCents: o.discount_cents,
      lines: o.lines.map((l: any) => ({
        lineId: l.line_id,
        sku: l.sku,
        qty: l.qty,
        unitPriceCents: l.unit_price_cents,
      })),
      totalCents: o.total_cents,
      status: o.status,
    })
  }
  return out
}
