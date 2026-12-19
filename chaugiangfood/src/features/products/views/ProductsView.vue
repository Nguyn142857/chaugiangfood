<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter, type LocationQuery } from 'vue-router'
import { useI18n } from 'vue-i18n'
import bannerVideo from '../../../assets/social image - square/1217-h264.mp4'
import steps6makeit from '../components/6StepsMake.vue'
import SearchProduct from '../../../components/common/SearchProduct.vue'
import ContactBackground from '../../home/components/ContactBackground2.vue'
import { breadcrumbState } from '../../../utils/breadcrumbState'

import footerproductAPV from '../components/FooterProductAPV.vue'
import { resolveUploadUrl } from '../../../services/api'
import { getProductCategories } from '../../../services/categories'
import { getProducts } from '../../../services/products'
import { setPageSeo } from '../../../seo/seo'
import { categoryPathSlug, findCategoryBySlug, isAllProductsCategory, productCategoryRoute } from '../utils/categoryRoute'
import { localizedText } from '../../../utils/localizedContent'

const route = useRoute()
const router = useRouter()
const { locale, t } = useI18n()

interface Product {
  id: number
  sku: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  slug: string
  shortDescription: string | null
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
  categoryNameZh?: string | null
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
  nameEn?: string | null
  nameZh?: string | null
  slug: string
  sortOrder: number
  description?: string | null
  descriptionEn?: string | null
  descriptionZh?: string | null
  imageUrl?: string | null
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
  return localizedText(locale.value, {
    vi: product.name,
    en: product.nameEn,
    zh: product.nameZh
  })
}

function categoryName(category: Category) {
  return localizedText(locale.value, {
    vi: category.name,
    en: category.nameEn,
    zh: category.nameZh
  })
}

function handleThumbnailError(event: Event, product: Product) {
  const image = event.currentTarget as HTMLImageElement
  image.removeAttribute('src')
  if (!failedImageIds.value.includes(product.id)) {
    failedImageIds.value.push(product.id)
  }
}

const heroVideoRef = ref<HTMLVideoElement | null>(null)
const products = ref<Product[]>([])
const categories = ref<Category[]>([])
const page = ref(0)
const pageSize = 15
const totalPages = ref(0)
const totalElements = ref(0)
const keyword = ref('')
const selectedCategoryId = ref<number | null>(null)
const loading = ref(false)

/**
 * Ảnh banner theo danh mục đang chọn (ảnh danh mục trong admin).
 * Chưa chọn danh mục, hoặc danh mục chưa có ảnh → giữ video mặc định.
 */
const categoryBanner = computed(() => {
  if (selectedCategoryId.value === null) return null
  const category = categories.value.find((item) => item.id === selectedCategoryId.value)
  const src = resolveUploadUrl(category?.imageUrl ?? null)
  return src && category ? { src, alt: categoryName(category) } : null
})
const error = ref('')
const categoryError = ref('')
const categoriesLoaded = ref(false)
/** Tăng mỗi lần tải xong danh sách để lưới sản phẩm chạy lại hiệu ứng xuất hiện. */
const gridVersion = ref(0)
/** true khi một lần tải sản phẩm bị hoãn vì URL chưa ở dạng cuối cùng (xem routeRedirectPending). */
let productsDeferred = false
const failedImageIds = ref<number[]>([])
let productController: AbortController | null = null
let categoryController: AbortController | null = null

function ensureVideoPlaying() {
  const video = heroVideoRef.value
  if (!video) return
  video.muted = true
  video.defaultMuted = true
  void video.play().catch(() => {
    // Bỏ qua nếu trình duyệt chặn autoplay trước tương tác đầu tiên
  })
}

async function loadProducts() {
  // URL sắp được chuyển hướng (link cũ, slug chưa chuẩn, slug không tồn tại): chờ URL cuối cùng rồi mới tải
  if (routeRedirectPending.value) {
    productsDeferred = true
    return
  }
  productsDeferred = false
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
    const result = await getProducts<ProductPage>(params, controller.signal)
    const mapped = result.content.map((item) => ({
      ...item,
      thumbnailUrl: resolveThumbnailUrl(
        item.thumbnailUrl || item.additionalImageUrls?.[0] || null
      )
    }))
    failedImageIds.value = []
    products.value = mapped
    gridVersion.value += 1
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
    categories.value = await getProductCategories<Category[]>(controller.signal)
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    categoryError.value = requestError instanceof Error
      ? requestError.message
      : 'Đã xảy ra lỗi khi tải danh mục sản phẩm.'
  } finally {
    if (categoryController === controller) categoriesLoaded.value = true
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
  delete query.categoryId

  void router.replace({ name: route.name ?? 'products', params: route.params, query })

  if (shouldReload) {
    void loadProducts()
  }
}

/** Giữ từ khóa tìm kiếm khi đổi danh mục, bỏ tham số cũ categoryId. */
function currentQueryWithoutCategory(): LocationQuery {
  const query = { ...route.query }
  delete query.categoryId
  return query
}

/** Nút danh mục đang được chọn; nút "tất cả sản phẩm" sáng khi chưa chọn danh mục nào. */
function isCategoryActive(category: Category) {
  return isAllProductsCategory(category)
    ? selectedCategoryId.value === null
    : selectedCategoryId.value === category.id
}

/** Link của nút danh mục; bấm lại danh mục đang chọn thì quay về tất cả sản phẩm. */
function categoryLink(category: Category) {
  const query = currentQueryWithoutCategory()
  return selectedCategoryId.value === category.id
    ? { name: 'products', query }
    : { ...productCategoryRoute(category), query }
}

function retry() {
  void loadProducts()
}

/** Cập nhật breadcrumb dưới header và tiêu đề/mô tả SEO theo danh mục đang chọn. */
function updateBreadcrumb() {
  const selectedCategory = categories.value.find(
    (category) => category.id === selectedCategoryId.value
  )
  if (!selectedCategory) {
    breadcrumbState.currentLabel = t('common.all')
    return
  }
  const name = categoryName(selectedCategory)
  breadcrumbState.currentLabel = name
  setPageSeo({
    title: name,
    description: localizedText(locale.value, {
      vi: selectedCategory.description,
      en: selectedCategory.descriptionEn,
      zh: selectedCategory.descriptionZh
    }) || undefined
  })
}

// --- Đồng bộ danh mục đang chọn với URL ---
const categorySlugParam = computed(() =>
  typeof route.params.categorySlug === 'string' ? route.params.categorySlug : ''
)
const legacyCategoryId = computed(() => {
  const value = route.query.categoryId
  const id = typeof value === 'string' ? Number(value) : NaN
  return Number.isInteger(id) && id > 0 ? id : null
})

/**
 * true khi URL hiện tại chưa phải URL cuối cùng: đang chờ danh mục để tra slug,
 * hoặc sắp chuyển hướng (link cũ ?categoryId=, slug chưa chuẩn hóa, slug không tồn tại).
 */
const routeRedirectPending = computed(() => {
  if (legacyCategoryId.value !== null) return true
  if (!categorySlugParam.value) return false
  if (!categoriesLoaded.value) return true
  const category = findCategoryBySlug(categories.value, categorySlugParam.value)
  return !category || categoryPathSlug(category) !== categorySlugParam.value
})

function setSelectedCategory(categoryId: number | null) {
  if (selectedCategoryId.value !== categoryId) {
    selectedCategoryId.value = categoryId
    page.value = 0
  }
}

// Khai báo trước watcher tải sản phẩm để danh mục được xác định trước khi tải
watch([categorySlugParam, legacyCategoryId, categoriesLoaded], () => {
  // Link cũ dạng /products?categoryId=3 → chuyển sang /products/category/<slug>
  if (legacyCategoryId.value !== null) {
    if (!categoriesLoaded.value) return
    const category = categories.value.find((item) => item.id === legacyCategoryId.value)
    const query = currentQueryWithoutCategory()
    void router.replace(category ? { ...productCategoryRoute(category), query } : { name: 'products', query })
    return
  }

  if (!categorySlugParam.value) {
    setSelectedCategory(null)
    return
  }
  if (!categoriesLoaded.value) return

  const category = findCategoryBySlug(categories.value, categorySlugParam.value)
  if (!category || isAllProductsCategory(category)) {
    // Slug không tồn tại (danh mục đã xóa hoặc đổi tên), hoặc là danh mục "tất cả sản phẩm"
    // (link cũ /products/category/all-product) → về trang tất cả sản phẩm
    void router.replace({ name: 'products', query: route.query })
    return
  }
  if (categoryPathSlug(category) !== categorySlugParam.value) {
    // Chuẩn hóa URL, ví dụ /products/category/TEA-Drink → /products/category/tea-drink
    void router.replace({ ...productCategoryRoute(category), query: route.query })
  }
  setSelectedCategory(category.id)
}, { immediate: true })

watch([keyword, selectedCategoryId, page], () => {
  void loadProducts()
})

// URL đã ổn định: chạy lại lần tải đã bị hoãn. flush 'post' để chạy SAU watcher tải sản phẩm phía trên,
// tránh gọi API 2 lần khi watcher đó đã tải rồi (cùng component nên thứ tự các watcher 'pre' không cố định).
watch(routeRedirectPending, (pending) => {
  if (!pending && productsDeferred) void loadProducts()
}, { flush: 'post' })

// route.path: đổi URL làm SEO bị đặt lại, nên phải ghi lại tiêu đề danh mục
watch([selectedCategoryId, categories, locale, () => route.path], updateBreadcrumb, { immediate: true })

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

onMounted(() => {
  ensureVideoPlaying()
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
      <video
        ref="heroVideoRef"
        :src="bannerVideo"
        class="hero-video"
        autoplay
        loop
        muted
        playsinline
        disablepictureinpicture
        disableremoteplayback
        tabindex="-1"
        aria-label="Châu Giang Food"
        @loadedmetadata="ensureVideoPlaying"
        @pause="ensureVideoPlaying"
      />
      <Transition name="category-banner">
        <img v-if="categoryBanner" :key="categoryBanner.src" :src="categoryBanner.src" :alt="categoryBanner.alt"
          class="category-banner-img" decoding="async" fetchpriority="high">
      </Transition>
    </header>

    <div class="products-container products-content">
      <SearchProduct class="product-search" @search="submitSearch" />

      <nav class="drink-category-nav" :aria-label="t('products.categories')">
        <ul class="drink-nav-list">
          <li v-for="category in categories" :key="category.id" class="drink-nav-item">
            <router-link :to="categoryLink(category)" class="drink-nav-btn"
              :class="{ 'is-active': isCategoryActive(category) }"
              :aria-current="isCategoryActive(category) ? 'page' : undefined">
              <span class="drink-nav-label">
                {{ categoryName(category) }}
              </span>
              <svg class="brush-stroke" viewBox="0 0 180 18" preserveAspectRatio="none" aria-hidden="true">
                <path d="M4 11.5C45 5.5 130 4.5 176 9.5C155 13.5 55 15.5 2 14.5C1 13.5 2 12 4 11.5Z"
                  fill="currentColor" />
              </svg>
            </router-link>
          </li>
        </ul>
      </nav>

      <p v-if="categoryError" class="inline-error" role="status">{{ categoryError }}</p>

      <div v-if="loading && products.length === 0" class="state-message" role="status">
        {{ t('products.loading') }}
      </div>

      <div v-else-if="error" class="state-message error-message" role="alert">
        <p>{{ error }}</p>
        <button class="retry-button" type="button" @click="retry">{{ t('common.retry') }}</button>
      </div>

      <div v-else-if="!loading && products.length === 0" class="state-message">
        {{ t('products.empty') }}
      </div>

      <div v-else :key="gridVersion" class="product-grid" :class="{ 'is-loading': loading }" :aria-busy="loading">
        <article v-for="product in products" :key="product.id" class="product-item">
          <router-link class="product-thumb"
            :to="{ name: 'product-detail', params: { slug: product.slug || String(product.id) } }">
            <img v-if="product.thumbnailUrl && !failedImageIds.includes(product.id)" :src="product.thumbnailUrl"
              :alt="productName(product)" class="product-thumb-img" loading="lazy" :style="productImageSize(product)"
              @error="handleThumbnailError($event, product)">
            <span v-else class="image-placeholder" aria-hidden="true">Châu Giang</span>
          </router-link>

          <div class="product-info">
            <h2 class="product-name">
              <router-link class="product-title"
                :to="{ name: 'product-detail', params: { slug: product.slug || String(product.id) } }">
                {{ productName(product) }}
              </router-link>
            </h2>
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

    <footerproductAPV />
    <steps6makeit />
    <div class="space"></div>
    <ContactBackground />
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
  position: relative;
  padding: clamp(1rem, 8vw, 2rem) 0;
  color: #fff;
}

/* Ảnh danh mục phủ đúng lên khung video, đổi danh mục thì chuyển mờ dần */
.category-banner-img {
  position: absolute;
  inset: clamp(1rem, 8vw, 2rem) 0;
  width: 100%;
  height: calc(100% - 2 * clamp(1rem, 8vw, 2rem));
  border-radius: 14px;
  object-fit: cover;
  user-select: none;
}

.category-banner-enter-active,
.category-banner-leave-active {
  transition: opacity 0.6s cubic-bezier(0.22, 1, 0.36, 1), transform 0.9s cubic-bezier(0.16, 1, 0.3, 1);
}

.category-banner-enter-from {
  opacity: 0;
  transform: scale(1.04);
}

.category-banner-leave-to {
  opacity: 0;
}

@media (prefers-reduced-motion: reduce) {
  .category-banner-enter-active,
  .category-banner-leave-active {
    transition: none;
  }
}

.hero-video {
  display: block;
  width: 100%;
  aspect-ratio: 2.35 / 1;
  height: auto;
  border-radius: 14px;
  object-fit: cover;
  pointer-events: none;
  user-select: none;
}

.hero-video::-webkit-media-controls,
.hero-video::-webkit-media-controls-enclosure {
  display: none !important;
}

.products-content {
  padding-top: 2rem;
}

.product-search {
  margin-bottom: 1.25rem;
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
  text-decoration: none;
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
  transition:
    color 0.22s ease,
    transform 0.28s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.drink-nav-btn:hover,
.drink-nav-btn.is-active {
  color: #08733c;
}

.drink-nav-btn:hover {
  transform: translateY(-2px);
}

.drink-nav-btn:active {
  transform: translateY(0) scale(0.95);
}

.drink-nav-btn:focus-visible {
  outline: 2px solid #8cc540;
  outline-offset: 3px;
  border-radius: 6px;
}

/* Danh mục vừa được chọn: chữ nảy nhẹ, nét cọ được vẽ lại từ trái sang phải */
.drink-nav-btn.is-active .drink-nav-label {
  animation: drink-label-pop 0.5s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.drink-nav-btn.is-active .brush-stroke {
  animation: drink-brush-draw 0.55s cubic-bezier(0.22, 1, 0.36, 1);
}

@keyframes drink-label-pop {
  0% { transform: scale(1); }
  40% { transform: scale(1.12); }
  100% { transform: scale(1); }
}

@keyframes drink-brush-draw {
  from { clip-path: inset(0 100% 0 0); opacity: 0.4; }
  to { clip-path: inset(0 0% 0 0); opacity: 0.9; }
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

.product-grid {
  transition: opacity 0.25s ease, filter 0.25s ease;
  width: 100%;
  max-width: 1300px;
  margin-inline: auto;
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 1.5rem 1rem;
  align-items: start;
}

/* Đang tải danh mục mới: giữ lưới cũ, làm mờ thay vì nhảy bố cục */
.product-grid.is-loading {
  opacity: 0.4;
  filter: saturate(0.5);
  pointer-events: none;
}

@media (prefers-reduced-motion: reduce) {
  .drink-nav-btn,
  .product-grid {
    transition: none;
  }

  .drink-nav-btn.is-active .drink-nav-label,
  .drink-nav-btn.is-active .brush-stroke {
    animation: none;
  }
}

.product-item {
  display: flex;
  flex-direction: column;
  min-width: 0;
  background: transparent;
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

@media (max-width: 1100px) {
  .product-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}

@media (max-width: 900px) {
  .hero-video {
    aspect-ratio: 2.35 / 1;
    height: auto;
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
    gap: 1.25rem 0.5rem;
  }

  .product-name {
    font-size: 0.86rem;
  }
}
</style>