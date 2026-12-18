import { apiBaseUrl } from './api'

export interface ContactSubmission {
  fullName: string
  phone: string
  email: string
  subject: string
  supportInfo: string
  sourcePage: string
}

export async function submitContact(payload: ContactSubmission): Promise<{ id?: number }> {
  const response = await fetch(`${apiBaseUrl}/api/contacts`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
  })

  if (!response.ok) {
    const responseText = await response.text()
    let serverMessage = ''
    if (responseText) {
      try {
        const body = JSON.parse(responseText) as { message?: string; detail?: string }
        serverMessage = body.message || body.detail || ''
      } catch {
        serverMessage = ''
      }
    }
    throw new Error(serverMessage || (
      response.status === 400
        ? 'Thông tin gửi lên chưa hợp lệ. Vui lòng kiểm tra lại các trường bắt buộc.'
        : `Gửi liên hệ thất bại (HTTP ${response.status}). Vui lòng thử lại sau.`
    ))
  }

  return response.json() as Promise<{ id?: number }>
}
