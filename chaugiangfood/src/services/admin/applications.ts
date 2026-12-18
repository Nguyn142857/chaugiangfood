import { apiBaseUrl } from '../api'
import type { AdminRequest } from './client'

export function createAdminApplicationsApi(request: AdminRequest, getToken: () => string) {
  return {
    list<T>(page: number, size: number): Promise<T> {
      return request<T>(`/api/admin/applications?page=${page}&size=${size}`)
    },
    review(id: number, body: unknown): Promise<void> {
      return request<void>(`/api/admin/applications/${id}`, {
        method: 'PATCH',
        body: JSON.stringify(body)
      })
    },
    async getCv(id: number, signal?: AbortSignal): Promise<Response> {
      const token = getToken()
      const response = await fetch(`${apiBaseUrl}/api/admin/applications/${id}/cv`, {
        headers: { Authorization: `Bearer ${token}` },
        signal
      })
      if (!response.ok) throw new Error('Không tải được hồ sơ đính kèm.')
      return response
    }
  }
}
