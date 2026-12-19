import type { AdminRequest } from './client'

/** Thư viện chứng nhận: mỗi chứng nhận tải ảnh lên một lần, sản phẩm chỉ chọn lại. */
export function createAdminCertificationsApi(request: AdminRequest) {
  const basePath = '/api/admin/certifications'
  return {
    list<T>(): Promise<T> {
      return request<T>(basePath)
    },
    save<T>(id: number, body: unknown): Promise<T> {
      return request<T>(id ? `${basePath}/${id}` : basePath, {
        method: id ? 'PUT' : 'POST',
        body: JSON.stringify(body)
      })
    },
    remove(id: number): Promise<void> {
      return request<void>(`${basePath}/${id}`, { method: 'DELETE' })
    }
  }
}
