import type { AdminRequest } from './client'
import { createAdminCrudApi } from './crud'

/** Loại lon / chai: quy cách đóng gói + MOQ mà sản phẩm chọn theo mã. */
export function createAdminPackagingTypesApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/packaging-types')
}

/** Loại vỏ (Lon, Chai PET ...): tên + đơn vị đếm mà loại bao bì chọn theo mã. */
export function createAdminPackagingKindsApi(request: AdminRequest) {
  return createAdminCrudApi(request, '/api/admin/packaging-kinds')
}
