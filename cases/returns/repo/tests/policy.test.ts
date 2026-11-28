import { test } from 'node:test'
import assert from 'node:assert/strict'
import { isReturnable } from '../src/policy/finalSale.ts'
import { refundCents } from '../src/policy/refund.ts'
import { order, product, ret } from './helpers.ts'

test('final sale is not returnable', () => {
  assert.equal(isReturnable(product({ finalSale: true })), false)
  assert.equal(isReturnable(product()), true)
})

test('refund is qty times unit price', () => {
  assert.equal(refundCents(order(), ret({ qty: 2 })), 24000)
})

test('refund for unknown line is zero', () => {
  assert.equal(refundCents(order(), ret({ lineId: 'nope' })), 0)
})
