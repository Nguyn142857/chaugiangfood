import type { AdminRequest } from './client'

export function createAdminContactsApi(request: AdminRequest) {
  return {
    list<T>(page: number, size: number): Promise<T> {
      return request<T>(`/api/admin/contacts?page=${page}&size=${size}`)
    },
    review(id: number, body: unknown): Promise<void> {
      return request<void>(`/api/admin/contacts/${id}`, {
        method: 'PATCH',
        body: JSON.stringify(body)
      })
    }
  }
}
