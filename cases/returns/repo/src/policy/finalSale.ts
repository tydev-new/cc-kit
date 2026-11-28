import type { Product } from '../types.ts'

// Final sale items are not returnable.
export function isReturnable(product: Product | undefined): boolean {
  if (product === undefined) return true
  return !product.finalSale
}
