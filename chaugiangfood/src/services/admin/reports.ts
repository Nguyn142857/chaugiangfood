import type { AdminRequest } from './client'

export function createAdminReportsApi(request: AdminRequest) {
  return {
    get<T>(): Promise<T> {
      return request<T>('/api/admin/reports')
    }
  }
}
