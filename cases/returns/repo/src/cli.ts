// Usage:
//   node --experimental-strip-types src/cli.ts report        summary over records/
//   node --experimental-strip-types src/cli.ts check RMA-ID  evaluate one return
import { RECORDS_DIR } from './config.ts'
import { loadAll } from './loaders/index.ts'
import { summarize } from './reports/summary.ts'
import { evaluateAll, evaluateReturn } from './services/returnsService.ts'

function main(argv: string[]): number {
  const [cmd, arg] = argv
  const data = loadAll(RECORDS_DIR)
  if (cmd === 'report') {
    console.log(summarize(data, evaluateAll(data)))
    return 0
  }
  if (cmd === 'check' && arg) {
    const ret = data.returns.find((r) => r.rmaId === arg)
    if (!ret) {
      console.error(`return not found: ${arg}`)
      return 1
    }
    const v = evaluateReturn(ret, data)
    console.log(`${v.rmaId}: eligible=${v.eligible} refundCents=${v.refundCents} reasons=${v.reasons.join(',')}`)
    return 0
  }
  console.error('usage: cli.ts report | check RMA-ID')
  return 2
}

process.exit(main(process.argv.slice(2)))
