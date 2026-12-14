<script setup lang="ts">
import { onMounted, onUnmounted, ref, watch } from 'vue'
import footerproduct from '../components/FooterProduct.vue'

interface Product {
  id: number
  sku: string
  name: string
  nameEn: string | null
  slug: string
  shortDescription: string | null
  manufacturer: string | null
  thumbnailUrl: string | null
  additionalImageUrls?: string[]
  isFeatured: boolean
}

interface ProductPage {
  content: Product[]
  page: number
  size: number
  totalElements: number
  totalPages: number
}

interface Category {
  id: number
  name: string
}

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
function resolveProductImageUrl(url: string | null) {
  if (!url) return null
  if (/^https?:\/\//i.test(url)) return url
  const normalizedUrl = url.startsWith('uploads/') ? `/${url}` : url
  return normalizedUrl.startsWith('/uploads/') ? `${apiBaseUrl}${normalizedUrl}` : normalizedUrl
}
const products = ref<Product[]>([])
const categories = ref<Category[]>([])
const page = ref(0)
const totalPages = ref(0)
const totalElements = ref(0)
const searchInput = ref('')
const keyword = ref('')
const categoryId = ref('')
const loading = ref(false)
const error = ref('')
const categoryError = ref('')
let productController: AbortController | null = null
let categoryController: AbortController | null = null

async function loadProducts() {
  productController?.abort()
  const controller = new AbortController()
  productController = controller
  loading.value = true
  error.value = ''

  const params = new URLSearchParams({
    page: String(page.value),
    size: '12'
  })
  if (keyword.value) params.set('keyword', keyword.value)
  if (categoryId.value) params.set('categoryId', categoryId.value)

  try {
    const response = await fetch(`${apiBaseUrl}/api/products?${params}`, {
      signal: controller.signal
    })
    if (!response.ok) {
      throw new Error(`Không thể tải sản phẩm (HTTP ${response.status}).`)
    }

    const result = (await response.json()) as ProductPage
    products.value = result.content.map((item) => ({
      ...item,
      thumbnailUrl: resolveProductImageUrl(
        item.thumbnailUrl || item.additionalImageUrls?.[0] || null
      )
    }))
    page.value = result.page
    totalPages.value = result.totalPages
    totalElements.value = result.totalElements
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    error.value = requestError instanceof Error
      ? requestError.message
      : 'Đã xảy ra lỗi khi tải danh sách sản phẩm.'
  } finally {
    if (productController === controller) loading.value = false
  }
}

async function loadCategories() {
  const controller = new AbortController()
  categoryController = controller
  categoryError.value = ''

  try {
    const response = await fetch(`${apiBaseUrl}/api/categories`, { signal: controller.signal })
    if (!response.ok) {
      throw new Error(`Không thể tải danh mục (HTTP ${response.status}).`)
    }
    categories.value = (await response.json()) as Category[]
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    categoryError.value = requestError instanceof Error
      ? requestError.message
      : 'Đã xảy ra lỗi khi tải danh mục.'
  }
}

function submitSearch() {
  const nextKeyword = searchInput.value.trim()
  if (keyword.value === nextKeyword && page.value === 0) {
    void loadProducts()
    return
  }
  keyword.value = nextKeyword
  page.value = 0
}

function changeCategory(event: Event) {
  categoryId.value = (event.target as HTMLSelectElement).value
  page.value = 0
}

function retry() {
  void loadProducts()
}

watch([keyword, categoryId, page], () => {
  void loadProducts()
})

onMounted(() => {
  void loadProducts()
  void loadCategories()
})

onUnmounted(() => {
  productController?.abort()
  categoryController?.abort()
})
</script>

<template>
  <section class="products-page">
    <header class="products-hero">
      <div class="products-container">
        <p class="eyebrow">CHÂU GIANG FOOD</p>
        <h1>Sản phẩm của chúng tôi</h1>
        <p class="hero-description">
          Khám phá các sản phẩm chất lượng từ Châu Giang Food.
        </p>
      </div>
    </header>

    <div class="products-container products-content">
      <form class="product-filters" @submit.prevent="submitSearch">
        <label class="search-control">
          <span class="sr-only">Tìm sản phẩm</span>
          <input
            v-model="searchInput"
            type="search"
            placeholder="Tìm theo tên hoặc mã sản phẩm"
          >
        </label>
        <label class="category-control">
          <span class="sr-only">Lọc theo danh mục</span>
          <select :value="categoryId" @change="changeCategory">
            <option value="">Tất cả danh mục</option>
            <option v-for="category in categories" :key="category.id" :value="category.id">
              {{ category.name }}
            </option>
          </select>
        </label>
        <button class="search-button" type="submit">Tìm kiếm</button>
      </form>

      <p v-if="categoryError" class="inline-error" role="status">{{ categoryError }}</p>
      <p v-else class="result-count">{{ totalElements }} sản phẩm</p>

      <div v-if="loading" class="state-message" role="status">
        Đang tải sản phẩm...
      </div>

      <div v-else-if="error" class="state-message error-message" role="alert">
        <p>{{ error }}</p>
        <button class="retry-button" type="button" @click="retry">Thử lại</button>
      </div>

      <div v-else-if="products.length === 0" class="state-message">
        Chưa có sản phẩm phù hợp.
      </div>

      <div v-else class="product-grid">
        <article v-for="product in products" :key="product.id" class="product-card">
          <div class="product-image">
            <img
              v-if="product.thumbnailUrl"
              :src="product.thumbnailUrl"
              :alt="product.name"
              loading="lazy"
            >
            <div v-else class="image-placeholder" aria-hidden="true">Châu Giang</div>
            <span v-if="product.isFeatured" class="featured-badge">Nổi bật</span>
          </div>
          <div class="product-info">
            <p class="product-sku">Mã: {{ product.sku }}</p>
            <h2>
              <router-link class="product-title" :to="{ name: 'product-detail', params: { slug: product.slug } }">
                {{ product.name }}
              </router-link>
            </h2>
            <p v-if="product.shortDescription" class="product-description">
              {{ product.shortDescription }}
            </p>
            <p v-if="product.manufacturer" class="product-manufacturer">
              Nhà sản xuất: {{ product.manufacturer }}
            </p>
            <div class="product-footer">
              <router-link class="contact-link" to="/contact">Liên hệ</router-link>
            </div>
          </div>
        </article>
      </div>

      <nav v-if="totalPages > 1 && !loading && !error" class="pagination" aria-label="Phân trang sản phẩm">
        <button
          type="button"
          :disabled="page === 0"
          @click="page -= 1"
        >
          Trang trước
        </button>
        <span>Trang {{ page + 1 }} / {{ totalPages }}</span>
        <button
          type="button"
          :disabled="page + 1 >= totalPages"
          @click="page += 1"
        >
          Trang sau
        </button>
      </nav>
    </div>
    <footerproduct />
  </section>
</template>

<style scoped>
.products-page {
  min-height: 65vh;
  color: #23332a;
  background: #f8faf7;
  padding-bottom: 4rem;
}

.products-container {
  width: min(1200px, calc(100% - 40px));
  margin: 0 auto;
}

.products-hero {
  padding: clamp(3rem, 8vw, 6rem) 0;
  color: #fff;
  background: linear-gradient(120deg, #075b36, #3c8a4c);
}

.eyebrow {
  margin: 0 0 0.75rem;
  color: #d3efaa;
  font-size: 0.85rem;
  font-weight: 700;
  letter-spacing: 0.16em;
}

.products-hero h1 {
  margin: 0;
  color: inherit;
  font-size: clamp(2rem, 5vw, 3.5rem);
  font-weight: 700;
  letter-spacing: normal;
}

.hero-description {
  margin-top: 0.75rem;
  color: rgba(255, 255, 255, 0.88);
}

.products-content {
  padding-top: 2rem;
}

.product-filters {
  display: grid;
  grid-template-columns: minmax(200px, 1fr) minmax(180px, 260px) auto;
  gap: 0.75rem;
  margin-bottom: 1.25rem;
}

.product-filters input,
.product-filters select {
  width: 100%;
  min-height: 46px;
  padding: 0.65rem 0.85rem;
  border: 1px solid #d6e0d7;
  border-radius: 8px;
  color: #23332a;
  background: #fff;
  font: inherit;
}

.search-button,
.retry-button {
  min-height: 46px;
  padding: 0.65rem 1.25rem;
  border: 0;
  border-radius: 8px;
  color: #fff;
  background: #08733c;
  font: inherit;
  font-weight: 600;
  cursor: pointer;
}

.result-count {
  margin: 0 0 1rem;
  color: #627268;
  font-size: 0.95rem;
}

.inline-error {
  margin: 0 0 1rem;
  color: #a5342b;
}

.state-message {
  padding: 3rem 1rem;
  border: 1px solid #e1e9e1;
  border-radius: 12px;
  color: #627268;
  background: #fff;
  text-align: center;
}

.error-message {
  color: #a5342b;
}

.retry-button {
  margin-top: 1rem;
}

.product-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 1.25rem;
}

.product-card {
  overflow: hidden;
  border: 1px solid #e4eae3;
  border-radius: 14px;
  background: #fff;
  box-shadow: 0 8px 24px rgba(27, 66, 39, 0.06);
}

.product-image {
  position: relative;
  display: grid;
  aspect-ratio: 4 / 3;
  place-items: center;
  overflow: hidden;
  background: #edf4e9;
}

.product-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.image-placeholder {
  color: #6a8b69;
  font-size: 1.1rem;
  font-weight: 700;
}

.featured-badge {
  position: absolute;
  top: 0.75rem;
  left: 0.75rem;
  padding: 0.3rem 0.65rem;
  border-radius: 20px;
  color: #fff;
  background: #e69b24;
  font-size: 0.75rem;
  font-weight: 700;
}

.product-info {
  padding: 1rem;
}

.product-sku,
.product-manufacturer {
  color: #718077;
  font-size: 0.82rem;
}

.product-info h2 {
  margin: 0.35rem 0 0.5rem;
  color: #1e3928;
  font-size: 1.15rem;
  font-weight: 700;
}

.product-title {
  color: inherit;
  text-decoration: none;
}

.product-title:hover {
  color: #08733c;
}

.product-description {
  display: -webkit-box;
  overflow: hidden;
  min-height: 2.8em;
  color: #5f6e64;
  font-size: 0.92rem;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.product-manufacturer {
  margin-top: 0.65rem;
}

.product-footer {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 0.75rem;
  margin-top: 1rem;
}

.contact-link {
  padding: 0.45rem 0.8rem;
  border-radius: 7px;
  color: #08733c;
  background: #eef7ec;
  font-size: 0.9rem;
  font-weight: 600;
  text-decoration: none;
}

.contact-link:hover {
  background: #dcefd8;
}

.pagination {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 1rem;
  margin-top: 2rem;
}

.pagination button {
  padding: 0.55rem 0.9rem;
  border: 1px solid #cbd9ce;
  border-radius: 7px;
  color: #285138;
  background: #fff;
  font: inherit;
  cursor: pointer;
}

.pagination button:disabled {
  color: #9da9a0;
  cursor: not-allowed;
}

.sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border: 0;
}

@media (max-width: 760px) {
  .product-filters {
    grid-template-columns: 1fr;
  }

  .product-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 0.8rem;
  }

  .product-info {
    padding: 0.8rem;
  }

  .product-footer {
    align-items: flex-start;
    flex-direction: column;
  }
}

@media (max-width: 480px) {
  .products-container {
    width: min(100% - 28px, 1200px);
  }

  .product-grid {
    grid-template-columns: 1fr;
  }
}
</style>
