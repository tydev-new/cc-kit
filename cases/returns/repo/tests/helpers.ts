import type { Data } from '../src/loaders/index.ts'
import type { Order, Product, ReturnRow } from '../src/types.ts'

export function product(over: Partial<Product> = {}): Product {
  return { sku: 'BT-100', name: 'Trail Boot', category: 'Boots', priceCents: 12000, finalSale: false, status: 'active', ...over }
}

export function order(over: Partial<Order> = {}): Order {
  return {
    orderId: 'HP-1', customerId: 'C1', email: 'a@example.com', placedAt: '2026-02-01T12:00:00Z', currency: 'USD',
    discountCode: null, discountCents: 0,
    lines: [{ lineId: 'HP-1-1', sku: 'BT-100', qty: 2, unitPriceCents: 12000 }],
    totalCents: 24000, status: 'delivered', ...over,
  }
}

export function ret(over: Partial<ReturnRow> = {}): ReturnRow {
  return {
    rmaId: 'R1', orderId: 'HP-1', lineId: 'HP-1-1', sku: 'BT-100', qty: 1, reason: 'SIZE',
    receivedDate: '2026-02-10', refundAmount: '12000', wms: 'WMS1', condition: 'new', notes: '', ...over,
  }
}

export function data(over: Partial<Data> = {}): Data {
  return {
    products: new Map([['BT-100', product()]]),
    customers: new Map(),
    orders: new Map([['HP-1', order()]]),
    returns: [ret()],
    ...over,
  }
}
