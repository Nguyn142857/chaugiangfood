// Cấu hình gọi API dùng chung cho toàn bộ frontend.

/** Base URL của backend. Để trống khi frontend và API chung domain (hoặc dùng Vite proxy lúc dev). */
export const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')

/**
 * Chuyển đường dẫn ảnh do backend trả về thành URL dùng được trên trình duyệt.
 * - URL tuyệt đối (http/https) giữ nguyên
 * - "uploads/..." hoặc "/uploads/..." được gắn apiBaseUrl
 * - đường dẫn khác (ảnh tĩnh của frontend) giữ nguyên
 */
export function resolveUploadUrl(url: string | null | undefined): string | null {
  const value = url?.trim()
  if (!value) return null
  if (/^https?:\/\//i.test(value)) return value
  const normalized = value.startsWith('uploads/') ? `/${value}` : value
  return normalized.startsWith('/uploads/') ? `${apiBaseUrl}${normalized}` : normalized
}

