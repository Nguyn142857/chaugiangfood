import { ref } from 'vue'
import { requestJson } from '../../services/api'
import { localizedText } from '../../utils/localizedContent'

/**
 * Nguyên liệu / mô hình sản xuất (OEM, ODM, ...), quản lý trong admin (mục "Nguyên liệu"),
 * lấy từ GET /api/production-models; sản phẩm lưu mã (VD OEM_ODM).
 */
export interface ProductionModel {
  id: number
  code: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  sortOrder: number
}

export const productionModels = ref<ProductionModel[]>([])
let loadingPromise: Promise<ProductionModel[]> | null = null

export function loadProductionModels(force = false): Promise<ProductionModel[]> {
  if (!force && loadingPromise) return loadingPromise
  loadingPromise = requestJson<ProductionModel[]>('/api/production-models')
    .then((items) => {
      productionModels.value = items
      return items
    })
    .catch((error) => {
      loadingPromise = null
      throw error
    })
  return loadingPromise
}

/** Tên nguyên liệu theo ngôn ngữ; chưa tải được danh sách thì hiện mã. */
export function productionModelName(code: string | null | undefined, locale: string) {
  if (!code) return ''
  const model = productionModels.value.find((item) => item.code === code)
  if (!model) return code.replace(/_/g, ' / ')
  return localizedText(locale, { vi: model.name, en: model.nameEn, zh: model.nameZh })
}
