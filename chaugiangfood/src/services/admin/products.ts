import type { AdminRequest } from './client'

export function createAdminProductsApi(request: AdminRequest) {
  return {
    list<T>(page: number, size: number, categoryId?: number | null): Promise<T> {
      const params = new URLSearchParams({ page: String(page), size: String(size) })
      if (categoryId !== undefined && categoryId !== null) {
        params.set('categoryId', String(categoryId))
      }
      return request<T>(`/api/products?${params}`)
    },
    getProductCategories<T>(): Promise<T> {
      return request<T>('/api/categories')
    },
    save<T>(id: number, body: unknown): Promise<T> {
      const path = id ? `/api/products/${id}` : '/api/products'
      return request<T>(path, {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(body)
      })
    },
    remove(id: number): Promise<void> {
      return request<void>(`/api/products/${id}`, { method: 'DELETE' })
    }
  }
}
