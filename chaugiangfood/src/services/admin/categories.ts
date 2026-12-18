import type { AdminRequest } from './client'

export type AdminCategoryKind = 'product' | 'news'

export function createAdminCategoriesApi(request: AdminRequest) {
  const pathFor = (kind: AdminCategoryKind) =>
    kind === 'product' ? '/api/admin/product-categories' : '/api/admin/news-categories'

  return {
    list<T>(kind: AdminCategoryKind): Promise<T> {
      return request<T>(pathFor(kind))
    },
    save<T>(kind: AdminCategoryKind, id: number, body: unknown): Promise<T> {
      const basePath = pathFor(kind)
      return request<T>(id ? `${basePath}/${id}` : basePath, {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(body)
      })
    },
    remove(id: number, kind: AdminCategoryKind): Promise<void> {
      return request<void>(`${pathFor(kind)}/${id}`, { method: 'DELETE' })
    }
  }
}
