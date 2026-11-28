export function warn(message: string): void {
  process.stderr.write(`warn: ${message}\n`)
}
