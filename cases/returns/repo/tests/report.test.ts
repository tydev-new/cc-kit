import { test } from 'node:test'
import assert from 'node:assert/strict'
import { summarize } from '../src/reports/summary.ts'
import { evaluateAll } from '../src/services/returnsService.ts'
import { data } from './helpers.ts'

test('summary contains totals and breakdowns', () => {
  const d = data()
  const text = summarize(d, evaluateAll(d))
  assert.match(text, /Return rows: 1/)
  assert.match(text, /SIZE/)
  assert.match(text, /Boots/)
  assert.match(text, /\$120\.00/)
})
