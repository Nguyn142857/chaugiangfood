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

/**
 * Danh mục "tất cả sản phẩm" do admin tạo trong database (ví dụ slug "All-product", tên "tất cả").
 * Danh mục này không có sản phẩm gắn riêng, nên link của nó phải về trang tất cả sản phẩm.
 */
const ALL_PRODUCTS_SLUGS = new Set(['all', 'all-product', 'all-products', 'tat-ca', 'tat-ca-san-pham'])

export function isAllProductsCategory(category: CategoryLike): boolean {
  return ALL_PRODUCTS_SLUGS.has(categoryPathSlug(category))
}

/**
 * Route của một danh mục: /products/category/<slug>,
 * riêng danh mục "tất cả sản phẩm" thì về /products.
 */
export function productCategoryRoute(category: CategoryLike) {
  if (isAllProductsCategory(category)) return { name: 'products' as const }
  return { name: 'products-category' as const, params: { categorySlug: categoryPathSlug(category) } }
}

/** Tìm danh mục khớp với slug trên URL (so sánh sau khi chuẩn hóa). */
export function findCategoryBySlug<T extends CategoryLike>(categories: T[], slug: string): T | undefined {
  const normalized = toSlug(slug)
  return categories.find((category) => categoryPathSlug(category) === normalized)
}
