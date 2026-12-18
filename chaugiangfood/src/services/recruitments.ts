import { apiBaseUrl, requestJson } from './api'

export function getOpenRecruitments<T>(): Promise<T> {
  return requestJson<T>(
    '/api/recruitments',
    {},
    () => 'Unable to load current openings.'
  )
}

export async function submitJobApplication(
  jobId: string,
  payload: FormData
): Promise<void> {
  const response = await fetch(`${apiBaseUrl}/api/recruitments/${jobId}/applications`, {
    method: 'POST',
    body: payload
  })
  if (!response.ok) {
    const message = await response.text()
    throw new Error(message || 'Không thể gửi hồ sơ lúc này.')
  }
}
