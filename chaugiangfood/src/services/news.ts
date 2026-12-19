import { apiBaseUrl, requestJson } from './api'

export function getNewsPage<T>(params: URLSearchParams, signal?: AbortSignal): Promise<T> {
  return requestJson<T>(
    `/api/news?${params}`,
    { signal },
    () => 'Unable to load news articles.'
  )
}

/** Danh mục tin đang bật kèm số bài đã xuất bản (articleCount). */
export function getNewsCategories<T>(signal?: AbortSignal): Promise<T> {
  return requestJson<T>('/api/news/categories', { signal }, () => 'Unable to load news categories.')
}

export function getNewsArticle<T>(slug: string, signal?: AbortSignal): Promise<T> {
  return requestJson<T>(
    `/api/news/${encodeURIComponent(slug)}`,
    { signal },
    (response) => response.status === 404
      ? 'Bài viết không tồn tại hoặc đã được gỡ xuống.'
      : 'Không thể tải bài viết lúc này.'
  )
}

export function getNewsImageUrl(path: string): string {
  if (/^(https?:)?\/\//i.test(path) || path.startsWith('data:')) return path
  return `${apiBaseUrl}${path.startsWith('/') ? '' : '/'}${path}`
}
