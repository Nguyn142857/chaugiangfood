import type { AdminRequest } from './client'

export function createAdminNewsApi(request: AdminRequest) {
  return {
    list<T>(page: number, size: number): Promise<T> {
      return request<T>(`/api/admin/news?page=${page}&size=${size}`)
    },
    /** Một bài viết (mọi trạng thái) theo slug, cho trang sửa /admin/news/{slug} */
    getBySlug<T>(slug: string): Promise<T> {
      return request<T>(`/api/admin/news/slug/${encodeURIComponent(slug)}`)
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
