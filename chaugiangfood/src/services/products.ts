import { requestJson } from './api'

export class ProductNotFoundError extends Error {}

export function getProducts<T>(params: URLSearchParams, signal?: AbortSignal): Promise<T> {
  return requestJson<T>(
    `/api/products?${params}`,
    { signal },
    (response) => `Không thể tải sản phẩm (HTTP ${response.status}).`
  )
}

export function getProductBySlug<T>(slug: string, signal?: AbortSignal): Promise<T> {
  return requestJson<T>(
    `/api/products/slug/${encodeURIComponent(slug)}`,
    { signal },
    (response) => response.status === 404
      ? new ProductNotFoundError('Không tìm thấy sản phẩm.')
      : `Không thể tải thông tin sản phẩm (HTTP ${response.status}).`
  )
}
