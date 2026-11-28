import { readFileSync } from 'node:fs'
import path from 'node:path'
import { parseCsv } from '../lib/csv.ts'
import { parseMoney } from '../lib/money.ts'
import type { Product } from '../types.ts'

export function loadProducts(dir: string): Map<string, Product> {
  const rows = parseCsv(readFileSync(path.join(dir, 'products.csv'), 'utf8'))
  const out = new Map<string, Product>()
  for (const r of rows) {
    out.set(r.sku, {
      sku: r.sku,
      name: r.name,
      category: r.category,
      priceCents: parseMoney(r.price_usd),
      finalSale: r.final_sale === '1',
      status: r.status,
    })
  }
  return out
}
