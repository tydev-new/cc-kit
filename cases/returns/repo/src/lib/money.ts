// Money helpers. All amounts inside the app are integer cents.

export function parseMoney(text: string): number {
  const cleaned = text.replace(/[$,\s]/g, '')
  if (cleaned === '') return 0
  return Math.round(parseFloat(cleaned) * 100)
}

export function formatMoney(cents: number): string {
  const sign = cents < 0 ? '-' : ''
  const abs = Math.abs(cents)
  const dollars = Math.floor(abs / 100).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',')
  return `${sign}$${dollars}.${(abs % 100).toString().padStart(2, '0')}`
}
