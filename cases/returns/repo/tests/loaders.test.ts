import { test } from 'node:test'
import assert from 'node:assert/strict'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { loadAll } from '../src/loaders/index.ts'

const fixtures = path.join(path.dirname(fileURLToPath(import.meta.url)), 'fixtures')

test('loads the fixture records', () => {
  const d = loadAll(fixtures)
  assert.equal(d.products.get('BT-100')?.priceCents, 12000)
  assert.equal(d.orders.get('HP-1')?.lines.length, 1)
  assert.equal(d.customers.get('C1')?.tier, 'rewards')
  assert.equal(d.returns[0].rmaId, 'R1')
})
