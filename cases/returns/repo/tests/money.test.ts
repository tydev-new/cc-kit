import { test } from 'node:test'
import assert from 'node:assert/strict'
import { formatMoney, parseMoney } from '../src/lib/money.ts'

test('parseMoney reads dollars with symbols', () => {
  assert.equal(parseMoney('$1,250.50'), 125050)
  assert.equal(parseMoney('24.5'), 2450)
})

test('parseMoney of blank is zero', () => {
  assert.equal(parseMoney(''), 0)
})

test('formatMoney', () => {
  assert.equal(formatMoney(125050), '$1,250.50')
  assert.equal(formatMoney(-5), '-$0.05')
})
