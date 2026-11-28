import { test } from 'node:test'
import assert from 'node:assert/strict'
import { evaluateAll, evaluateReturn } from '../src/services/returnsService.ts'
import { data, product, ret } from './helpers.ts'

test('eligible return gets a refund', () => {
  const v = evaluateReturn(ret(), data())
  assert.deepEqual(v, { rmaId: 'R1', eligible: true, reasons: [], refundCents: 12000 })
})

test('final sale is rejected', () => {
  const d = data({ products: new Map([['BT-100', product({ finalSale: true })]]) })
  const v = evaluateReturn(ret(), d)
  assert.equal(v.eligible, false)
  assert.deepEqual(v.reasons, ['final_sale'])
})

test('missing order', () => {
  const v = evaluateReturn(ret({ orderId: 'HP-404' }), data())
  assert.deepEqual(v.reasons, ['order_not_found'])
})

test('unknown reason does not block', () => {
  const v = evaluateReturn(ret({ reason: 'too itchy' }), data())
  assert.equal(v.eligible, true)
  assert.deepEqual(v.reasons, ['unknown_reason'])
})

test('evaluateAll maps every row', () => {
  assert.equal(evaluateAll(data()).length, 1)
})
