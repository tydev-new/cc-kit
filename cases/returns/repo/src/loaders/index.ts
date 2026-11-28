import { loadCustomers } from './customers.ts'
import { loadOrders } from './orders.ts'
import { loadProducts } from './products.ts'
import { loadReturns } from './returns.ts'

export function loadAll(dir: string) {
  return {
    products: loadProducts(dir),
    customers: loadCustomers(dir),
    orders: loadOrders(dir),
    returns: loadReturns(dir),
  }
}

export type Data = ReturnType<typeof loadAll>
