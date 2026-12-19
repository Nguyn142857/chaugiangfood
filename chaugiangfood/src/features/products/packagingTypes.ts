import { ref } from 'vue'
import { requestJson } from '../../services/api'
import { localizedText } from '../../utils/localizedContent'

/**
 * Loại lon / chai (quy cách đóng gói B2B + MOQ). Danh sách quản lý trong admin (mục "Loại bao bì"),
 * lấy từ GET /api/packaging-types; sản phẩm lưu mã loại bao bì (VD CAN_330_SLEEK).
 * MOQ: 1 container / SKU, cho phép ghép vị — chỉ hiện khi loại bao bì đã có loại container.
 */
/**
 * Bao bì 4 cấp: Loại vỏ (Lon, Chai) > Chất liệu (nhôm, PET) > Kiểu (Slim, Sleek, Vuông ...) > Dung tích.
 * Ba cấp đầu là mã, danh sách quản lý trong admin; cấp cuối là loại bao bì (kèm quy cách đóng thùng).
 */
export type PackagingKind = string
export type PackagingStyle = string

export interface PackagingOption {
  unitsPerCarton: number
  /** Số thùng mỗi container; null khi chưa có số liệu */
  cartonsPerContainer?: number | null
}

export interface PackagingType {
  id: number
  code: string
  /** Loại vỏ, suy ra từ chất liệu */
  kind: PackagingKind
  /** Mã chất liệu (VD aluminium, pet) */
  material: string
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

/** Chất liệu (thuộc loại vỏ) hoặc kiểu (thuộc chất liệu); parentCode là mã mục cha. */
export interface PackagingNodeItem {
  id: number
  code: string
  parentCode: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  sortOrder: number
}

/** Danh sách dùng chung cho cả website và admin; tải một lần, admin gọi lại với force sau khi sửa. */
export const packagingTypes = ref<PackagingType[]>([])
export const packagingKinds = ref<PackagingKindItem[]>([])
export const packagingMaterials = ref<PackagingNodeItem[]>([])
export const packagingStyles = ref<PackagingNodeItem[]>([])
let loadingPromise: Promise<PackagingType[]> | null = null

/** Tải loại bao bì kèm loại vỏ, chất liệu và kiểu (cần đủ để ghép tên, đơn vị và chọn theo cấp). */
export function loadPackagingTypes(force = false): Promise<PackagingType[]> {
  if (!force && loadingPromise) return loadingPromise
  loadingPromise = Promise.all([
    requestJson<PackagingType[]>('/api/packaging-types'),
    requestJson<PackagingKindItem[]>('/api/packaging-kinds'),
    requestJson<PackagingNodeItem[]>('/api/packaging-materials'),
    requestJson<PackagingNodeItem[]>('/api/packaging-styles')
  ])
    .then(([items, kinds, materials, styles]) => {
      packagingTypes.value = items
      packagingKinds.value = kinds
      packagingMaterials.value = materials
      packagingStyles.value = styles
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

function findNode(list: PackagingNodeItem[], code?: string | null) {
  return code ? list.find((item) => item.code === code) : undefined
}

function nodeName(node: PackagingNodeItem | undefined, code: string, locale: string) {
  return node ? localizedText(locale, { vi: node.name, en: node.nameEn, zh: node.nameZh }) : code
}

/** Tên chất liệu / kiểu theo ngôn ngữ; chưa tải được danh sách thì dùng mã. */
export function packagingMaterialName(code: string, locale: string) {
  return nodeName(findNode(packagingMaterials.value, code), code, locale)
}

export function packagingStyleName(code: string, locale: string) {
  return nodeName(findNode(packagingStyles.value, code), code, locale)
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

/** Tên ngắn tiếng Việt cho admin, VD "Lon nhôm 330ml (Sleek)". */
export function packagingAdminName(type: Pick<PackagingType, 'kind' | 'material' | 'sizeMl' | 'style'>) {
  const kind = findKind(type.kind)?.name || type.kind
  const material = packagingMaterialName(type.material, 'vi')
  const style = type.style ? ` (${packagingStyleName(type.style, 'vi')})` : ''
  return `${kind} ${material} ${type.sizeMl}ml${style}`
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

/** Tên loại bao bì theo ngôn ngữ, VD "Lon nhôm 330ml (Sleek)" / "330ml aluminium can (Sleek)". */
export function packagingTypeLabel(type: PackagingType, t: Translate, locale: string) {
  const base = t('products.packagingName', {
    kind: packagingKindName(type.kind, locale),
    material: packagingMaterialName(type.material, locale),
    size: type.sizeMl
  })
  return type.style ? `${base} (${packagingStyleName(type.style, locale)})` : base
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
