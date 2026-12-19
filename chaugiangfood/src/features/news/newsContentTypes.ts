import { ref } from 'vue'
import { requestJson } from '../../services/api'
import { localizedText } from '../../utils/localizedContent'

/**
 * Loại nội dung bài viết (Tin tức, Sự kiện, ...), quản lý trong admin (mục "Loại nội dung"),
 * lấy từ GET /api/news-content-types. Bài viết lưu mã (eventType, VD EVENT);
 * trang chi tiết có đường dẫn /home/blog/{urlSlug}/{slug bài}.
 */
export interface NewsContentType {
  id: number
  code: string
  urlSlug: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  sortOrder: number
}

export const newsContentTypes = ref<NewsContentType[]>([])
let loadingPromise: Promise<NewsContentType[]> | null = null

export function loadNewsContentTypes(force = false): Promise<NewsContentType[]> {
  if (!force && loadingPromise) return loadingPromise
  loadingPromise = requestJson<NewsContentType[]>('/api/news-content-types')
    .then((items) => {
      newsContentTypes.value = items
      return items
    })
    .catch((error) => {
      loadingPromise = null
      throw error
    })
  return loadingPromise
}

function findType(code?: string | null) {
  return code ? newsContentTypes.value.find((item) => item.code === code) : undefined
}

/** Tên loại nội dung theo ngôn ngữ; chưa tải được danh sách thì hiện mã. */
export function newsContentTypeName(code: string | null | undefined, locale: string) {
  const type = findType(code)
  if (!type) return code || ''
  return localizedText(locale, { vi: type.name, en: type.nameEn, zh: type.nameZh })
}

/** Đoạn đường dẫn của loại nội dung, VD "event"; chưa tải được danh sách thì dùng mã viết thường. */
export function newsContentTypeSlug(code: string | null | undefined) {
  return findType(code)?.urlSlug || (code || 'news').toLowerCase()
}
