import { toSlug } from '../../../utils/validation'

/** Các route hiển thị danh sách sản phẩm (tất cả hoặc theo danh mục) — dùng chung một component. */
export const PRODUCT_LIST_ROUTE_NAMES = ['products', 'products-category'] as const

export interface CategoryLike {
  id: number
  name: string
  slug?: string | null
}

/**
 * Slug dùng trên URL cho danh mục. Slug trong database do admin nhập có thể chứa
 * khoảng trắng hoặc chữ hoa (ví dụ "sparkling-fruit -drink"), nên luôn chuẩn hóa lại.
 */
export function categoryPathSlug(category: CategoryLike): string {
  return toSlug(category.slug || category.name) || String(category.id)
}

/** Route tới trang sản phẩm đã lọc theo danh mục: /products/category/<slug> */
export function productCategoryRoute(category: CategoryLike) {
  return { name: 'products-category' as const, params: { categorySlug: categoryPathSlug(category) } }
}

/** Tìm danh mục khớp với slug trên URL (so sánh sau khi chuẩn hóa). */
export function findCategoryBySlug<T extends CategoryLike>(categories: T[], slug: string): T | undefined {
  const normalized = toSlug(slug)
  return categories.find((category) => categoryPathSlug(category) === normalized)
}
