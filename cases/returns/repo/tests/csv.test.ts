import { test } from 'node:test'
import assert from 'node:assert/strict'
import { parseCsv } from '../src/lib/csv.ts'

test('parses header and rows', () => {
  assert.deepEqual(parseCsv('a,b\n1,2\n3,4\n'), [{ a: '1', b: '2' }, { a: '3', b: '4' }])
})

test('handles quotes, commas and escaped quotes', () => {
  assert.deepEqual(parseCsv('a,b\n"x,y","say ""hi"""\n'), [{ a: 'x,y', b: 'say "hi"' }])
})

test('handles CRLF and a missing final newline', () => {
  assert.deepEqual(parseCsv('a\r\n1\r\n2'), [{ a: '1' }, { a: '2' }])
})
