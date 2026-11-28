import { test } from 'node:test'
import assert from 'node:assert/strict'
import { withinWindow } from '../src/policy/window.ts'
import { order, ret } from './helpers.ts'

test('inside the window', () => {
  assert.equal(withinWindow(order(), ret({ receivedDate: '2026-02-20' })), true)
})

test('outside the window', () => {
  assert.equal(withinWindow(order(), ret({ receivedDate: '2026-04-01' })), false)
})

test('unparseable received date is outside', () => {
  assert.equal(withinWindow(order(), ret({ receivedDate: '' })), false)
})
