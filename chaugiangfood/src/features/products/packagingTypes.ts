import { ref } from 'vue'
import { requestJson } from '../../services/api'
import { localizedText } from '../../utils/localizedContent'

/**
 * Loại lon / chai (quy cách đóng gói B2B + MOQ). Danh sách quản lý trong admin (mục "Loại bao bì"),
 * lấy từ GET /api/packaging-types; sản phẩm lưu mã loại bao bì (VD CAN_330_SLEEK).
 * MOQ: 1 container / SKU, cho phép ghép vị — chỉ hiện khi loại bao bì đã có loại container.
 */
/** Mã loại vỏ (VD can, pet), danh sách quản lý trong admin (mục "Loại vỏ") */
export type PackagingKind = string
export type PackagingStyle = 'slim' | 'standard' | 'sleek' | 'square'

export interface PackagingOption {
  unitsPerCarton: number
  /** Số thùng mỗi container; null khi chưa có số liệu */
  cartonsPerContainer?: number | null
}

export interface PackagingType {
  id: number
  code: string
  kind: PackagingKind
  sizeMl: number
  style?: PackagingStyle | null
  /** Loại container: 20' hoặc 40'; null khi chưa có số liệu */
  containerFeet?: 20 | 40 | null
  sortOrder: number
  /** Các cách đóng thùng */
  options: PackagingOption[]
}

/** Loại vỏ: tên ghép vào tên bao bì (VD "Lon" → "Lon 330ml") và đơn vị đếm (VD "lon" → "24 lon/thùng"). */
export interface PackagingKindItem {
  id: number
  code: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  unit: string
  unitEn?: string | null
  unitZh?: string | null
  sortOrder: number
}

/** Danh sách dùng chung cho cả website và admin; tải một lần, admin gọi lại với force sau khi sửa. */
export const packagingTypes = ref<PackagingType[]>([])
export const packagingKinds = ref<PackagingKindItem[]>([])
let loadingPromise: Promise<PackagingType[]> | null = null

/** Tải loại bao bì kèm loại vỏ (cần cả hai để ghép tên và đơn vị). */
export function loadPackagingTypes(force = false): Promise<PackagingType[]> {
  if (!force && loadingPromise) return loadingPromise
  loadingPromise = Promise.all([
    requestJson<PackagingType[]>('/api/packaging-types'),
    requestJson<PackagingKindItem[]>('/api/packaging-kinds')
  ])
    .then(([items, kinds]) => {
      packagingTypes.value = items
      packagingKinds.value = kinds
      return items
    })
    .catch((error) => {
      loadingPromise = null
      throw error
    })
  return loadingPromise
}

export function findPackagingType(code?: string | null): PackagingType | undefined {
  return code ? packagingTypes.value.find((item) => item.code === code) : undefined
}

function findKind(code: string) {
  return packagingKinds.value.find((item) => item.code === code)
}

/** Tên loại vỏ theo ngôn ngữ; chưa tải được danh sách thì dùng mã. */
export function packagingKindName(code: string, locale: string) {
  const kind = findKind(code)
  return kind ? localizedText(locale, { vi: kind.name, en: kind.nameEn, zh: kind.nameZh }) : code
}

/** Đơn vị đếm theo ngôn ngữ (VD lon / cans / 罐); chưa tải được danh sách thì dùng mã. */
export function packagingKindUnit(code: string, locale: string) {
  const kind = findKind(code)
  return kind ? localizedText(locale, { vi: kind.unit, en: kind.unitEn, zh: kind.unitZh }) : code
}

/** Loại đã đủ số liệu container để tự hiện MOQ "1 x 20' FCL / SKU". */
export function hasContainerSpec(type?: PackagingType): type is PackagingType & { containerFeet: 20 | 40 } {
  return !!type?.containerFeet
}

const ADMIN_STYLE_LABELS: Record<PackagingStyle, string> = {
  slim: 'Slim', standard: 'Standard', sleek: 'Sleek', square: 'Vuông'
}

/** Tên ngắn tiếng Việt cho admin, VD "Lon 330ml (Sleek)". */
export function packagingAdminName(type: Pick<PackagingType, 'kind' | 'sizeMl' | 'style'>) {
  const kind = findKind(type.kind)?.name || type.kind
  return `${kind} ${type.sizeMl}ml${type.style ? ` (${ADMIN_STYLE_LABELS[type.style]})` : ''}`
}

/** Mô tả đầy đủ cho admin, VD "Lon 330ml (Sleek) — 24 lon/thùng, 12 lon/thùng — container 20'". */
export function packagingAdminLabel(type: PackagingType) {
  const unit = findKind(type.kind)?.unit || type.kind
  const units = type.options.map((option) => `${option.unitsPerCarton} ${unit}/thùng`).join(', ')
  const parts = [packagingAdminName(type)]
  if (units) parts.push(units)
  parts.push(hasContainerSpec(type) ? `container ${type.containerFeet}'` : 'chưa có số liệu container')
  return parts.join(' — ')
}

type Translate = (key: string, params?: Record<string, unknown>) => string

/** Tên loại bao bì theo ngôn ngữ, VD "Lon 330ml (Sleek)" / "330ml can (Sleek)". */
export function packagingTypeLabel(type: PackagingType, t: Translate, locale: string) {
  const base = t('products.packagingName', { name: packagingKindName(type.kind, locale), size: type.sizeMl })
  return type.style ? `${base} (${t(`products.packagingStyle.${type.style}`)})` : base
}

/** Các dòng quy cách đóng gói, VD "24 lon/thùng, 2.220 thùng / container 20'". */
export function packagingLines(type: PackagingType, t: Translate, locale: string) {
  const numberFormat = new Intl.NumberFormat(locale === 'vi' ? 'vi-VN' : locale === 'zh' ? 'zh-CN' : 'en-US')
  const unit = packagingKindUnit(type.kind, locale)
  return type.options.map((option) => option.cartonsPerContainer && type.containerFeet
    ? t('products.packagingLine', {
      units: option.unitsPerCarton,
      unit,
      cartons: numberFormat.format(option.cartonsPerContainer),
      feet: type.containerFeet
    })
    : t('products.packagingLineCarton', { units: option.unitsPerCarton, unit }))
}

/** MOQ theo container; rỗng khi loại bao bì chưa có số liệu container. */
export function packagingMoq(type: PackagingType, t: Translate) {
  return hasContainerSpec(type) ? t('products.moqContainer', { feet: type.containerFeet }) : ''
}
