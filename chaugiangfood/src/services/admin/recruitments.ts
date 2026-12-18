import type { AdminRequest } from './client'

export function createAdminRecruitmentsApi(request: AdminRequest) {
  return {
    list<T>(page: number, size: number): Promise<T> {
      return request<T>(`/api/admin/recruitments?page=${page}&size=${size}`)
    },
    save<T>(id: number, body: unknown): Promise<T> {
      const path = id ? `/api/admin/recruitments/${id}` : '/api/admin/recruitments'
      return request<T>(path, {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(body)
      })
    },
    close(id: number): Promise<void> {
      return request<void>(`/api/admin/recruitments/${id}`, { method: 'DELETE' })
    }
  }
}
