import type { AdminRequest } from './client'
import { createAdminCrudApi } from './crud'

/** Loại lon / chai: quy cách đóng gói + MOQ mà sản phẩm chọn theo mã. */
export function createAdminPackagingTypesApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/packaging-types')
}

/** Chất liệu (thuộc loại vỏ) và kiểu bao bì (thuộc chất liệu). */
export function createAdminPackagingMaterialsApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/packaging-materials')
}

export function createAdminPackagingStylesApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/packaging-styles')
}

/** Loại vỏ (Lon, Chai ...): tên + đơn vị đếm mà loại bao bì chọn theo mã. */
export function createAdminPackagingKindsApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/packaging-kinds')
}
