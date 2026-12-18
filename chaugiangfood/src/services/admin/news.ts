import type { AdminRequest } from './client'

export function createAdminNewsApi(request: AdminRequest) {
  return {
    list<T>(page: number, size: number): Promise<T> {
      return request<T>(`/api/admin/news?page=${page}&size=${size}`)
    },
    listCategories<T>(): Promise<T> {
      return request<T>('/api/admin/news-categories')
    },
    save<T>(id: number, body: unknown): Promise<T> {
      const path = id ? `/api/admin/news/${id}` : '/api/admin/news'
      return request<T>(path, {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(body)
      })
    },
    remove(id: number): Promise<void> {
      return request<void>(`/api/admin/news/${id}`, { method: 'DELETE' })
    }
  }
}
