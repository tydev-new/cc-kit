import { readFileSync } from 'node:fs'
import path from 'node:path'
import type { Customer } from '../types.ts'

export function loadCustomers(dir: string): Map<string, Customer> {
  const raw = JSON.parse(readFileSync(path.join(dir, 'customers.json'), 'utf8')) as Array<Record<string, string | null>>
  const out = new Map<string, Customer>()
  for (const c of raw) {
    out.set(c.customer_id as string, {
      customerId: c.customer_id as string,
      email: c.email as string,
      name: c.name as string,
      tier: c.tier as string,
      country: c.country as string,
      accountStatus: c.account_status as string,
      mergedInto: c.merged_into ?? null,
    })
  }
  return out
}
