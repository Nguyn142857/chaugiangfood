// Cấu hình gọi API dùng chung cho toàn bộ frontend.

/** Base URL của backend. Để trống khi frontend và API chung domain (hoặc dùng Vite proxy lúc dev). */
export const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')

export async function requestJson<T>(
  path: string,
  init: RequestInit = {},
  getErrorMessage?: (response: Response) => string | Error
): Promise<T> {
  const response = await fetch(`${apiBaseUrl}${path}`, init)
  if (!response.ok) {
    const error = getErrorMessage?.(response)
    throw error instanceof Error
      ? error
      : new Error(error || `Yêu cầu thất bại (HTTP ${response.status}).`)
  }
  return response.json() as Promise<T>
}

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

