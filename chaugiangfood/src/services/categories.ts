import { requestJson } from './api'

export function getProductCategories<T>(
  signal?: AbortSignal,
  errorPrefix = 'Không thể tải danh mục'
): Promise<T> {
  return requestJson<T>(
    '/api/categories',
    { signal },
    (response) => `${errorPrefix} (HTTP ${response.status}).`
  )
}
