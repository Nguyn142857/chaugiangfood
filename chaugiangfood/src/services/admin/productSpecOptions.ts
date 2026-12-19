import type { AdminRequest } from './client'
import { createAdminCrudApi } from './crud'

/** Nguyên liệu (OEM / ODM ...) mà sản phẩm chọn theo mã. */
export function createAdminProductionModelsApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/production-models')
}

/** Loại nội dung bài viết (Tin tức, Sự kiện ...) mà bài viết chọn theo mã. */
export function createAdminNewsContentTypesApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/news-content-types')
}

/** Các mốc hạn sử dụng (số tháng) mà sản phẩm chọn. */
export function createAdminShelfLifeOptionsApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/shelf-life-options')
}
