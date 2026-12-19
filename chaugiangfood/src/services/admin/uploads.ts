import type { AdminRequest } from './client'

export function createAdminUploadsApi(request: AdminRequest) {
  return {
    upload<T>(file: File, folder: 'news' | 'products' | 'categories' | 'certifications'): Promise<T> {
      const payload = new FormData()
      payload.append('file', file)
      payload.append('folder', folder)
      return request<T>('/api/admin/uploads', { method: 'POST', body: payload })
    }
  }
}
