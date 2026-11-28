// Shared types. Erasable TypeScript only (no enums, no parameter properties), so Node can run
// the files directly with type stripping and no build step.

export type Currency = 'USD' | 'CAD'

export interface Product {
  sku: string
  name: string
  category: string
  priceCents: number
  finalSale: boolean
  status: string
}

export interface Customer {
  customerId: string
  email: string
  name: string
  tier: string
  country: string
  accountStatus: string
  mergedInto: string | null
}

export interface OrderLine {
  lineId: string
  sku: string
  qty: number
  unitPriceCents: number
}

export interface Order {
  orderId: string
  customerId: string | null
  email: string
  placedAt: string // ISO 8601, UTC
  currency: Currency
  discountCode: string | null
  discountCents: number
  lines: OrderLine[]
  totalCents: number
  status: string
}

export interface ReturnRow {
  rmaId: string
  orderId: string
  lineId: string
  sku: string
  qty: number
  reason: string
  receivedDate: string
  refundAmount: string
  wms: string
  condition: string
  notes: string
}

export interface Verdict {
  rmaId: string
  eligible: boolean
  reasons: string[]
  refundCents: number
}
