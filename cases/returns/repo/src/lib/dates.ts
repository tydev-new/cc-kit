// Date helpers.

export function daysBetween(fromIso: string, to: Date): number {
  const from = new Date(fromIso)
  return Math.floor((to.getTime() - from.getTime()) / (24 * 60 * 60 * 1000))
}

export function parseReceived(text: string): Date | null {
  const t = text.trim()
  if (t === '') return null
  const d = new Date(t)
  return Number.isNaN(d.getTime()) ? null : d
}
