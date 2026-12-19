import type { AdminRequest } from './client'

/** API thêm / sửa / xóa dạng danh sách đơn giản: GET list, POST tạo, PUT sửa theo id, DELETE xóa. */
export function createAdminCrudApi(request: AdminRequest, basePath: string) {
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
