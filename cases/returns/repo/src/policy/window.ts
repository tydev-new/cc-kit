import { RETURN_WINDOW_DAYS } from '../config.ts'
import { daysBetween, parseReceived } from '../lib/dates.ts'
import type { Order, ReturnRow } from '../types.ts'

// Returns must reach the warehouse within RETURN_WINDOW_DAYS of the order being placed.
export function withinWindow(order: Order, ret: ReturnRow): boolean {
  const received = parseReceived(ret.receivedDate)
  if (received === null) return false
  return daysBetween(order.placedAt, received) <= RETURN_WINDOW_DAYS
}
