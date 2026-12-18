import { apiBaseUrl } from '../api'

export type AdminRequest = <T>(path: string, init?: RequestInit) => Promise<T>

export function createAdminRequest(
  getToken: () => string,
  onUnauthorized: () => void
): AdminRequest {
  return async <T>(path: string, init: RequestInit = {}): Promise<T> => {
    const headers = new Headers(init.headers)
    const token = getToken()
    if (token) headers.set('Authorization', `Bearer ${token}`)
    if (init.body && !(init.body instanceof FormData)) {
      headers.set('Content-Type', 'application/json')
    }
    const response = await fetch(`${apiBaseUrl}${path}`, { ...init, headers })

    if (response.status === 401) {
      onUnauthorized()
      throw new Error('Phiên đăng nhập không hợp lệ hoặc đã hết hạn. Vui lòng đăng nhập lại.')
    }
    if (response.status === 403) {
      throw new Error('Tài khoản đã đăng nhập nhưng chưa được cấp quyền quản trị. Hãy đăng xuất và dùng tài khoản có role ADMIN hoặc SUPER_ADMIN.')
    }
    if (!response.ok) {
      const body = await response.text()
      let message = body || `Yêu cầu thất bại (${response.status})`
      try {
        const parsed = JSON.parse(body) as { detail?: string; message?: string; error?: string }
        message = parsed.detail || parsed.message || parsed.error || message
      } catch {
        // Keep the response text when the server does not return JSON.
      }
      throw new Error(message)
    }
    if (response.status === 204) return undefined as T
    return response.json() as Promise<T>
  }
}
