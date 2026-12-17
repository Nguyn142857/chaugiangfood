<script setup lang="ts">
import { onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import bannerImage from '../../../assets/social image - square/signature mail 2.jpg'
import steps6makeit from '../components/6StepsMake.vue'
import SearchProduct from '../../../components/common/SearchProduct.vue'
import ContactBackground from '../../home/components/ContactBackground2.vue'
import { breadcrumbState } from '../../../utils/breadcrumbState'

import footerproductAPV from '../components/FooterProductAPV.vue'
import { apiBaseUrl, resolveUploadUrl } from '../../../services/api'

const route = useRoute()
const router = useRouter()
const { locale, t } = useI18n()

interface Product {
  id: number
  sku: string
  name: string
  nameEn: string | null
  slug: string
  shortDescription: string | null
  manufacturer: string | null
  volume: string | null
  thumbnailUrl: string | null
  additionalImageUrls?: string[]
  isFeatured: boolean
  categories?: ProductCategory[]
}

interface ProductCategory {
  categoryId: number
  categoryName: string | null
  categoryNameEn: string | null
  isPrimary: boolean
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
  nameEn: string | null
  slug: string
  sortOrder: number
}


const resolveThumbnailUrl = (url: string | null) => resolveUploadUrl(url)

function productImageSize(product: Product) {
  const volumeText = product.volume?.trim() || ''
  const match = volumeText.match(/([\d.,]+)\s*(l|ml)\b/i)
  if (!match) return { '--volume-image-size': '70%' }

  const value = Number(match[1].replace(',', '.'))
  if (!Number.isFinite(value)) return { '--volume-image-size': '70%' }

  const volumeMl = match[2].toLowerCase() === 'l' ? value * 1000 : value
  const minVolumeMl = 250
  const maxVolumeMl = 490
  const minSize = 62
  const maxSize = 90
  const progress = Math.min(1, Math.max(0, (volumeMl - minVolumeMl) / (maxVolumeMl - minVolumeMl)))
  const imageSize = Math.round(minSize + progress * (maxSize - minSize))

  return { '--volume-image-size': `${imageSize}%` }
}


function productName(product: Product) {
  return locale.value === 'en' && product.nameEn ? product.nameEn : product.name
}

function handleThumbnailError(event: Event, product: Product) {
  const image = event.currentTarget as HTMLImageElement
  image.removeAttribute('src')
  if (!failedImageIds.value.includes(product.id)) {
    failedImageIds.value.push(product.id)
  }
}

const products = ref<Product[]>([])
const categories = ref<Category[]>([])
const page = ref(0)
const pageSize = 15
const totalPages = ref(0)
const totalElements = ref(0)
const keyword = ref('')
const selectedCategoryId = ref<number | null>(null)
const loading = ref(false)
const error = ref('')
const categoryError = ref('')
const failedImageIds = ref<number[]>([])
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
    size: String(pageSize),
    direction: 'ASC'
  })
  if (keyword.value) params.set('keyword', keyword.value)
  if (selectedCategoryId.value !== null) {
    params.set('categoryId', String(selectedCategoryId.value))
  }

  try {
    const response = await fetch(`${apiBaseUrl}/api/products?${params}`, {
      signal: controller.signal
    })
    if (!response.ok) {
      throw new Error(`Không thể tải sản phẩm (HTTP ${response.status}).`)
    }

    const result = (await response.json()) as ProductPage
    const mapped = result.content.map((item) => ({
      ...item,
      thumbnailUrl: resolveThumbnailUrl(
        item.thumbnailUrl || item.additionalImageUrls?.[0] || null
      )
    }))
    failedImageIds.value = []
    products.value = mapped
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
      : 'Đã xảy ra lỗi khi tải danh mục sản phẩm.'
  }
}

function submitSearch(searchTerm: string) {
  const nextKeyword = searchTerm.trim()
  const shouldReload = keyword.value === nextKeyword && page.value === 0

  if (!shouldReload) {
    keyword.value = nextKeyword
    page.value = 0
  }

  const query = { ...route.query }
  if (nextKeyword) {
    query.search = nextKeyword
  } else {
    delete query.search
  }
  if (selectedCategoryId.value !== null) {
    query.categoryId = String(selectedCategoryId.value)
  } else {
    delete query.categoryId
  }

  void router.replace({ name: 'products', query })

  if (shouldReload) {
    void loadProducts()
  }
}

function selectCategory(categoryId: number) {
  const nextCategoryId = selectedCategoryId.value === categoryId ? null : categoryId
  if (selectedCategoryId.value === nextCategoryId && page.value === 0) {
    void loadProducts()
    return
  }
  selectedCategoryId.value = nextCategoryId
  page.value = 0
}

function retry() {
  void loadProducts()
}

function updateBreadcrumb() {
  const selectedCategory = categories.value.find(
    (category) => category.id === selectedCategoryId.value
  )
  breadcrumbState.currentLabel = selectedCategory
    ? (locale.value === 'en'
      ? selectedCategory.nameEn || selectedCategory.name
      : selectedCategory.name)
    : t('common.all')
}

watch([keyword, selectedCategoryId, page], () => {
  void loadProducts()
})

watch([selectedCategoryId, categories], updateBreadcrumb, { immediate: true })

watch(
  () => route.query.search,
  (value) => {
    const nextKeyword = typeof value === 'string' ? value.trim() : ''
    if (keyword.value !== nextKeyword) {
      keyword.value = nextKeyword
      page.value = 0
    }
  },
  { immediate: true }
)

watch(
  () => route.query.categoryId,
  (value) => {
    const categoryId = typeof value === 'string' ? Number(value) : NaN
    const nextCategoryId = Number.isInteger(categoryId) && categoryId > 0 ? categoryId : null
    if (selectedCategoryId.value !== nextCategoryId) {
      selectedCategoryId.value = nextCategoryId
      page.value = 0
    }
  },
  { immediate: true }
)

onMounted(() => {
  void loadProducts()
  void loadCategories()
})

onUnmounted(() => {
  productController?.abort()
  categoryController?.abort()
  breadcrumbState.currentLabel = ''
})
</script>

<template>
  <section class="products-page">
    <header class="products-hero">
      <img :src="bannerImage" alt="Châu Giang Food" class="hero-image" loading="lazy">
    </header>

    <div class="products-container products-content">
      <SearchProduct class="product-search" @search="submitSearch" />

      <nav class="drink-category-nav" :aria-label="t('products.categories')">
        <ul class="drink-nav-list">
          <li v-for="category in categories" :key="category.id" class="drink-nav-item">
            <button type="button" class="drink-nav-btn" :class="{ 'is-active': selectedCategoryId === category.id }"
              :aria-pressed="selectedCategoryId === category.id" @click="selectCategory(category.id)">
              <span class="drink-nav-label">
                {{ locale === 'en' && category.nameEn ? category.nameEn : category.name }}
              </span>
              <svg class="brush-stroke" viewBox="0 0 180 18" preserveAspectRatio="none" aria-hidden="true">
                <path d="M4 11.5C45 5.5 130 4.5 176 9.5C155 13.5 55 15.5 2 14.5C1 13.5 2 12 4 11.5Z"
                  fill="currentColor" />
              </svg>
            </button>
          </li>
        </ul>
      </nav>

      <p v-if="categoryError" class="inline-error" role="status">{{ categoryError }}</p>
      <!-- <p v-else class="result-count">{{ t('products.count', { count: totalElements }) }}</p> -->

      <div v-if="loading" class="state-message" role="status">
        {{ t('products.loading') }}
      </div>

      <div v-else-if="error" class="state-message error-message" role="alert">
        <p>{{ error }}</p>
        <button class="retry-button" type="button" @click="retry">{{ t('common.retry') }}</button>
      </div>

      <div v-else-if="products.length === 0" class="state-message">
        {{ t('products.empty') }}
      </div>

      <div v-else class="product-grid">
        <article v-for="product in products" :key="product.id" class="product-item">
          <router-link class="product-thumb"
            :to="{ name: 'product-detail', params: { slug: product.slug || String(product.id) } }">
            <img v-if="product.thumbnailUrl && !failedImageIds.includes(product.id)" :src="product.thumbnailUrl"
              :alt="productName(product)" class="product-thumb-img" loading="lazy"
              :style="productImageSize(product)"
              @error="handleThumbnailError($event, product)">
            <span v-else class="image-placeholder" aria-hidden="true">Châu Giang</span>
          </router-link>

          <div class="product-info">
            <h2 class="product-name">
              <router-link
                class="product-title"
                :to="{ name: 'product-detail', params: { slug: product.slug || String(product.id) } }"
              >
                {{ productName(product) }}
              </router-link>
            </h2>
            <!-- <p v-if="primaryCategory(product)" class="product-category-label">
              {{ categoryName(primaryCategory(product)) }}
            </p>
            <p v-if="product.volume" class="product-volume">
              {{ product.volume }}
            </p> -->
          </div>
        </article>
      </div>

      <nav v-if="totalPages > 1 && !loading && !error" class="pagination" :aria-label="t('products.pagination')">
        <button type="button" :disabled="page === 0" @click="page -= 1">
          {{ t('common.previous') }}
        </button>
        <span>{{ t('common.page') }} {{ page + 1 }} / {{ totalPages }}</span>
        <button type="button" :disabled="page + 1 >= totalPages" @click="page += 1">
          {{ t('common.next') }}
        </button>
      </nav>
    </div>

    <!-- <footerproduct /> -->
    <footerproductAPV />
    <steps6makeit/>
    <div class="space"></div>
    <ContactBackground/>
  </section>
</template>

<style scoped>
.space {
  height: 4rem;
}
.products-page {
  min-height: 65vh;
  color: #23332a;
  padding-bottom: 4rem;
}

.products-container {
  width: min(1600px, calc(100% - 40px));
  margin: 0 auto;
}

.products-hero {
  padding: clamp(1rem, 8vw, 2rem) 0;
  color: #fff;
}

.hero-image {
  display: block;
  width: 100%;
  border-radius: 14px;
  object-fit: cover;
}

.products-content {
  padding-top: 2rem;
}

.product-search {
  margin-bottom: 1.25rem;
}

.product-category-label {
  margin: 0.3rem 0;
  color: #65756a;
  font-size: 0.85rem;
}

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

.drink-category-nav {
  margin-bottom: 1.25rem;
  padding: 0.35rem 0;
}

.drink-nav-list {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  align-items: center;
  gap: 0.4rem clamp(0.85rem, 2vw, 1.75rem);
  margin: 0 auto;
  padding: 0;
  list-style: none;
}

.drink-nav-item {
  flex: 0 1 auto;
}

.drink-nav-btn {
  position: relative;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0.45rem 0.35rem 0.6rem;
  border: 0;
  background: transparent;
  color: #23332a;
  font: inherit;
  font-size: 0.95rem;
  font-weight: 600;
  cursor: pointer;
  transition: color 0.22s ease;
}

.drink-nav-btn:hover,
.drink-nav-btn.is-active {
  color: #08733c;
}

.drink-nav-label {
  position: relative;
  z-index: 2;
  white-space: nowrap;
}

.brush-stroke {
  position: absolute;
  left: 0;
  bottom: 1px;
  width: 100%;
  height: 10px;
  color: #8cc540;
  z-index: 1;
  pointer-events: none;
  opacity: 0;
  clip-path: inset(0 100% 0 0);
  transform: rotate(-1.5deg);
  transition:
    clip-path 0.32s cubic-bezier(0.22, 1, 0.36, 1),
    opacity 0.18s ease;
}

.drink-nav-btn:hover .brush-stroke,
.drink-nav-btn.is-active .brush-stroke {
  opacity: 0.9;
  clip-path: inset(0 0% 0 0);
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
  color: #627268;
  text-align: center;
}

.error-message {
  color: #a5342b;
}

.retry-button {
  margin-top: 1rem;
}

.product-search {
  display: flex;
  justify-content: center;
  width: min(100%, 1400px);
  margin: 0 auto 4rem;
}

/* Lưới 5 sản phẩm / hàng, tối đa 1300px */
.product-grid {
  width: 100%;
  max-width: 1300px;
  margin-inline: auto;
  border: 12px #000;
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 1.5rem 1rem;
  align-items: start;
}

.product-item {
  display: flex;
  flex-direction: column;
  min-width: 0;
  border: 1px #000 transparent;
  background: transparent;
  box-shadow: none;

}

.product-thumb {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  aspect-ratio: 4 / 5;  
  padding: 0.5rem;
  overflow: hidden;
  background: transparent;
  text-decoration: none;
}

.product-thumb-img {
  display: block;
  width: var(--volume-image-size, 70%);
  height: var(--volume-image-size, 70%);
  max-width: 90%;
  max-height: 90%;
  object-fit: contain;
  object-position: center;
  transition: transform 0.25s ease;
}

.product-item:hover .product-thumb img {
  transform: scale(1.04);
}

.image-placeholder {
  color: #6a8b69;
  font-size: 0.95rem;
  font-weight: 700;
}

.product-info {
  padding: 0.65rem 0.25rem 0;
  text-align: center;
}

.product-name {
  margin: 0 0 0.2rem;
  color: #1e3928;
  font-size: 0.98rem;
  font-weight: 700;
  line-height: 1.35;
}

.product-title {
  color: inherit;
  text-decoration: none;
}

.product-title:hover {
  color: #08733c;
}

.product-volume {
  margin: 0;
  color: #627268;
  font-size: 0.86rem;
  font-weight: 500;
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

@media (max-width: 1100px) {
  .product-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}

@media (max-width: 760px) {
  .drink-nav-list {
    flex-wrap: nowrap;
    justify-content: flex-start;
    gap: 0.25rem 1rem;
    overflow-x: auto;
    padding-bottom: 0.35rem;
    scrollbar-width: none;
  }

  .drink-nav-list::-webkit-scrollbar {
    display: none;
  }

  .product-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 1rem 0.75rem;
  }

  .product-info {
    padding: 0.55rem 0.15rem 0;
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