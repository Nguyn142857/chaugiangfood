import { apiBaseUrl } from '../api'

export interface AdminLoginResponse {
  accessToken: string
  expiresIn?: number
}

export async function loginAdmin(email: string, password: string): Promise<AdminLoginResponse> {
  const response = await fetch(`${apiBaseUrl}/api/auth/login`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password })
  })
  if (!response.ok) throw new Error('Email hoặc mật khẩu không chính xác.')
  return response.json() as Promise<AdminLoginResponse>
}
