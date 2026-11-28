import { fileURLToPath } from 'node:url'
import path from 'node:path'

const here = path.dirname(fileURLToPath(import.meta.url))

// Override with RETURNS_RECORDS_DIR.
export const RECORDS_DIR = process.env.RETURNS_RECORDS_DIR ?? path.resolve(here, '..', 'records')

export const RETURN_WINDOW_DAYS = 30
export const DAY_MS = 24 * 60 * 60 * 1000

export const KNOWN_REASONS = ['SIZE', 'DEFECT', 'NOT_AS_DESC', 'CHANGED_MIND', 'DAMAGED_SHIP']
