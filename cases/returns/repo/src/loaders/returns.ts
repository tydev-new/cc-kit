import { readFileSync } from 'node:fs'
import path from 'node:path'
import { parseCsv } from '../lib/csv.ts'
import type { ReturnRow } from '../types.ts'

export function loadReturns(dir: string): ReturnRow[] {
  const rows = parseCsv(readFileSync(path.join(dir, 'returns.csv'), 'utf8'))
  return rows.map((r) => ({
    rmaId: r.rma_id,
    orderId: r.order_id,
    lineId: r.line_id,
    sku: r.sku,
    qty: parseInt(r.qty, 10),
    reason: r.reason,
    receivedDate: r.received_date,
    refundAmount: r.refund_amount,
    wms: r.wms,
    condition: r.condition,
    notes: r.notes,
  }))
}
