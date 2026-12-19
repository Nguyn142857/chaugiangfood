<script setup lang="ts">
import { computed, nextTick, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import footerproductAPV from '../components/FooterProductAPV.vue'
import Steps6make from '../components/6StepsMake.vue'
import SearchProduct from '../../../components/common/SearchProduct.vue'
import { breadcrumbState } from '../../../utils/breadcrumbState'
import { useStickyMedia } from '../../../utils/stickyMedia'
import { resolveUploadUrl } from '../../../services/api'
import {
  getProducts,
  getProductBySlug,
  ProductNotFoundError
} from '../../../services/products'
import { absoluteUrl, setPageSeo, setStructuredData } from '../../../seo/seo'
import { localizedText } from '../../../utils/localizedContent'
import {
  findPackagingType, hasContainerSpec, loadPackagingTypes, packagingLines, packagingMoq, packagingTypeLabel
} from '../packagingTypes'
import { loadProductionModels, productionModelName } from '../productionModels'

interface Product {
  id: number
  sku: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  slug: string
  shortDescription: string | null
  shortDescriptionEn?: string | null
  shortDescriptionZh?: string | null
  description: string | null
  descriptionEn?: string | null
  descriptionZh?: string | null
  volume: string | null
  packingSpecification: string | null
  packingSpecificationEn?: string | null
  packingSpecificationZh?: string | null
  safetyCertificate: string | null
  sellingPoints: string | null
  sellingPointsEn?: string | null
  sellingPointsZh?: string | null
  packagingType?: string | null
  productionModel?: string | null
  shelfLifeMonths?: number | null
  moq: string | null
  thumbnailUrl: string | null
  additionalImageUrls?: string[]
  isFeatured: boolean
  categories?: ProductCategory[]
}

interface ProductCategory {
  categoryId: number
  categoryName: string | null
  categoryNameEn?: string | null
  categoryNameZh?: string | null
  isPrimary: boolean
}

const route = useRoute()
const { locale, t } = useI18n()

const resolveThumbnailUrl = (url: string | null) => resolveUploadUrl(url)

const product = ref<Product | null>(null)
const loading = ref(true)
const error = ref('')
const notFound = ref(false)
const mainImageFailed = ref(false)
const selectedImageUrl = ref('')
const galleryImages = computed(() => {
  const urls = [product.value?.thumbnailUrl, ...(product.value?.additionalImageUrls || [])]
  return [...new Set(urls.filter((url): url is string => Boolean(url)))]
})
const failedRelatedImageIds = ref<number[]>([])
const relatedProducts = ref<Product[]>([])
const relatedLoading = ref(false)
const relatedError = ref('')
const detailMediaColumnRef = ref<HTMLElement | null>(null)
const detailImageRef = ref<HTMLElement | null>(null)
const { mediaStyle: detailImageStyle, updatePosition: updateStickyMedia } =
  useStickyMedia(detailMediaColumnRef, detailImageRef)
let controller: AbortController | null = null
let relatedController: AbortController | null = null

const slug = computed(() => String(route.params.slug ?? ''))

function updateBreadcrumb(productItem: Product) {
  const category = productItem.categories?.find((item) => item.isPrimary)
    || productItem.categories?.[0]

  breadcrumbState.currentLabel = productName(productItem)
  breadcrumbState.categoryLabel = category
    ? localizedText(locale.value, {
      vi: category.categoryName,
      en: category.categoryNameEn,
      zh: category.categoryNameZh
    })
    : ''
  breadcrumbState.categoryTo = category
    ? `/products?categoryId=${category.categoryId}`
    : ''
}

function productName(item: Product) {
  return localizedText(locale.value, {
    vi: item.name,
    en: item.nameEn,
    zh: item.nameZh
  })
}

function categoryName(category: ProductCategory) {
  return localizedText(locale.value, {
    vi: category.categoryName,
    en: category.categoryNameEn,
    zh: category.categoryNameZh
  })
}

function categoryLabels(categories?: ProductCategory[]) {
  return (categories || [])
    .map(categoryName)
    .filter(Boolean)
    .join(', ')
}

interface DetailRow {
  label: string
  /** Nhiều dòng (VD các cách đóng thùng); dòng đầu có thể là tiêu đề loại bao bì */
  lines: string[]
}

const productionModelLabel = computed(() => productionModelName(product.value?.productionModel, locale.value))

/**
 * Bảng thông số B2B: Dung tích, Nhà sản xuất, Nguyên liệu (OEM/ODM), Chứng nhận (chỉ tên gọn),
 * Quy cách đóng gói + MOQ (theo loại lon/chai, nếu chưa chọn thì dùng chữ admin nhập), Hạn sử dụng.
 */
const detailRows = computed<DetailRow[]>(() => {
  if (!product.value) return []
  const item = product.value
  const packaging = findPackagingType(item.packagingType)
  const packingText = localizedText(locale.value, {
    vi: item.packingSpecification, en: item.packingSpecificationEn,
    zh: item.packingSpecificationZh
  }).trim()
  const row = (label: string, ...values: (string | null | undefined)[]): DetailRow => {
    const lines = values.map((value) => value?.trim() || '').filter(Boolean)
    return { label, lines: lines.length ? lines : ['—'] }
  }
  return [
    row(t('products.volume'), item.volume),
    row(t('products.manufacturer'), t('products.manufacturerName')),
    row(t('products.rawMaterials'), productionModelLabel.value),
    row(t('products.safety'), item.safetyCertificate),
    packaging
      ? row(t('products.packing'), packagingTypeLabel(packaging, t, locale.value),
        ...(packaging.options.length ? packagingLines(packaging, t, locale.value) : [packingText]))
      : row(t('products.packing'), packingText),
    row(t('products.shelfLife'), item.shelfLifeMonths ? t('products.shelfLifeValue', { months: item.shelfLifeMonths }) : ''),
    row(t('products.moq'), hasContainerSpec(packaging) ? packagingMoq(packaging, t) : item.moq)
  ]
})

function handleMainImageError(event: Event) {
  const image = event.currentTarget as HTMLImageElement
  image.removeAttribute('src')
  mainImageFailed.value = true
}

function handleRelatedImageError(event: Event, itemId: number) {
  const image = event.currentTarget as HTMLImageElement
  image.removeAttribute('src')
  if (!failedRelatedImageIds.value.includes(itemId)) {
    failedRelatedImageIds.value.push(itemId)
  }
}

async function loadRelatedProducts(currentProduct: Product) {
  relatedController?.abort()
  const requestController = new AbortController()
  relatedController = requestController
  relatedProducts.value = []
  failedRelatedImageIds.value = []
  relatedLoading.value = true
  relatedError.value = ''

  try {
    const params = new URLSearchParams({ page: '0', size: '8' })
    const category =
      currentProduct.categories?.find((item) => item.isPrimary) || currentProduct.categories?.[0]
    if (category) params.set('categoryId', String(category.categoryId))

    const result = await getProducts<{ content: Product[] }>(params, requestController.signal)
    relatedProducts.value = result.content
      .filter((item) => item.id !== currentProduct.id)
      .slice(0, 4)
      .map((item) => ({
        ...item,
        thumbnailUrl: resolveThumbnailUrl(item.thumbnailUrl)
      }))
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    relatedError.value =
      requestError instanceof Error
        ? requestError.message
        : 'Đã xảy ra lỗi khi tải sản phẩm liên quan.'
  } finally {
    if (relatedController === requestController) relatedLoading.value = false
  }
}

async function loadProduct(currentSlug: string) {
  controller?.abort()
  relatedController?.abort()
  relatedProducts.value = []
  relatedError.value = ''
  mainImageFailed.value = false
  const requestController = new AbortController()
  controller = requestController
  product.value = null
  breadcrumbState.currentLabel = ''
  breadcrumbState.categoryLabel = ''
  breadcrumbState.categoryTo = ''
  loading.value = true
  error.value = ''
  notFound.value = false
  // Danh sách loại bao bì (tải một lần); lỗi thì bảng thông số dùng quy cách / MOQ admin nhập tay
  void loadPackagingTypes().catch(() => undefined)
  void loadProductionModels().catch(() => undefined)

  try {
    const data = await getProductBySlug<Product>(currentSlug, requestController.signal)
    const resolvedProduct: Product = {
      ...data,
      thumbnailUrl: resolveThumbnailUrl(data.thumbnailUrl),
      additionalImageUrls: (data.additionalImageUrls || []).map(resolveThumbnailUrl).filter((url): url is string => Boolean(url))
    }
    product.value = resolvedProduct
    selectedImageUrl.value = resolvedProduct.thumbnailUrl || resolvedProduct.additionalImageUrls?.[0] || ''
    updateBreadcrumb(resolvedProduct)
    void loadRelatedProducts(resolvedProduct)
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    if (requestError instanceof ProductNotFoundError) {
      notFound.value = true
      return
    }
    error.value =
      requestError instanceof Error
        ? requestError.message
        : 'Đã xảy ra lỗi khi tải thông tin sản phẩm.'
  } finally {
    if (controller === requestController) loading.value = false
  }
}

function retry() {
  void loadProduct(slug.value)
}

function plainText(value: string | null | undefined) {
  if (!value) return ''
  // DOMParser tạo tài liệu tách biệt, không chạy script hay tải ảnh trong nội dung
  const html = value.replace(/<\/?(p|div|br|li|h[1-6])\b[^>]*>/gi, ' ')
  const text = new DOMParser().parseFromString(html, 'text/html').body.textContent || ''
  return text.replace(/\s+/g, ' ').trim()
}

// Cập nhật tiêu đề, mô tả, ảnh chia sẻ và dữ liệu có cấu trúc Product cho Google
watch([product, locale], ([item]) => {
  if (!item) return
  const name = productName(item)
  const description = plainText(
    localizedText(locale.value, {
      vi: item.shortDescription, en: item.shortDescriptionEn,
      zh: item.shortDescriptionZh
    }) || localizedText(locale.value, {
      vi: item.description, en: item.descriptionEn, zh: item.descriptionZh
    })
  ).slice(0, 300)
  const images = [item.thumbnailUrl, ...(item.additionalImageUrls || [])]
    .filter((url): url is string => Boolean(url))
    .map(absoluteUrl)
  setPageSeo({ title: name, description: description || undefined, image: item.thumbnailUrl })
  setStructuredData('page', {
    '@context': 'https://schema.org',
    '@type': 'Product',
    name,
    sku: item.sku || undefined,
    description: description || undefined,
    image: images.length ? images : undefined,
    manufacturer: { '@type': 'Organization', name: t('products.manufacturerName') }
  })
})

watch(
  slug,
  (value) => {
    if (value) void loadProduct(value)
  },
  { immediate: true }
)

watch(product, () => {
  void nextTick(updateStickyMedia)
})

onUnmounted(() => {
  controller?.abort()
  relatedController?.abort()
  breadcrumbState.currentLabel = ''
  breadcrumbState.categoryLabel = ''
  breadcrumbState.categoryTo = ''
})
</script>

<template>
  <section class="product-detail-page">
    <div class="detail-container">
      <SearchProduct class="detail-search" navigate-to-products />

      <div v-if="loading" class="detail-state" role="status">{{ t('products.loadingDetail') }}</div>

      <div v-else-if="error" class="detail-state error-state" role="alert">
        <p>{{ error }}</p>
        <button type="button" class="primary-button" @click="retry">{{ t('common.retry') }}</button>
      </div>

      <div v-else-if="notFound || !product" class="detail-state">
        <h1>{{ t('products.notFound') }}</h1>
        <p>{{ t('products.notFoundText') }}</p>
        <router-link class="primary-button" :to="{ name: 'products' }">
          {{ t('products.backToProducts') }}
        </router-link>
      </div>

      <article v-else class="product-detail">
        <section class="product-overview">
          <div ref="detailMediaColumnRef" class="detail-media-column">
            <div ref="detailImageRef" class="detail-sticky-media" :style="detailImageStyle">
              <div class="detail-image">
                <Transition name="product-gallery-image" mode="out-in">
                  <img
                    v-if="selectedImageUrl && !mainImageFailed"
                    :key="selectedImageUrl"
                    :src="selectedImageUrl"
                    fetchpriority="high"
                    :alt="productName(product)"
                    @error="handleMainImageError"
                  />
                </Transition>
                <div v-if="!selectedImageUrl || mainImageFailed" class="image-placeholder" aria-hidden="true">
                  Châu Giang
                </div>
                <span v-if="product.isFeatured" class="featured-badge">{{ t('products.featured') }}</span>
              </div>
              <div v-if="galleryImages.length > 1" class="product-image-gallery-frame" aria-label="Ảnh sản phẩm">
                <button
                  v-for="(imageUrl, index) in galleryImages"
                  :key="`${imageUrl}-${index}`"
                  type="button"
                  :class="{ active: selectedImageUrl === imageUrl }"
                  :aria-pressed="selectedImageUrl === imageUrl"
                  :aria-label="`Xem ảnh ${index + 1} của ${productName(product)}`"
                  @click="selectedImageUrl = imageUrl; mainImageFailed = false"
                >
                  <img :src="imageUrl" :alt="`${productName(product)} - ảnh ${index + 1}`" loading="lazy" decoding="async">
                </button>
              </div>
            </div>
          </div>

          <div class="overview-specs-container">
            <div class="overview-specs">
              <h1>{{ productName(product) }}</h1>
              <p v-if="categoryLabels(product.categories)" class="product-categories">
                {{ categoryLabels(product.categories) }}
              </p>

              <div v-if="detailRows.length" class="specs-panel">
                <h2>{{ t('products.specs') }}</h2>
                <dl class="specification-list"> 
                  <div v-for="row in detailRows" :key="row.label" class="specification-row">
                    <dt class="detail-label">{{ row.label }}</dt>
                    <dd>
                      <span v-for="(line, index) in row.lines" :key="index" class="specification-line"
                        :class="{ 'specification-line--title': row.lines.length > 1 && index === 0 }">{{ line }}</span>
                    </dd>
                  </div>
                </dl>
              </div>

              <div class="overview-actions">
                <router-link class="primary-button" to="/contact">{{ t('common.contactUs') }}</router-link>
              </div>
            </div>
          </div>
        </section>

        <section v-if="product.description || product.descriptionEn || product.descriptionZh" class="detail-section">
          <h2>{{ t('products.info') }}</h2>
          <p class="long-copy">
            {{ localizedText(locale, {
              vi: product.description, en: product.descriptionEn,
              zh: product.descriptionZh
            }) }}
          </p>
        </section>

        <section v-if="product.sellingPoints || product.sellingPointsEn || product.sellingPointsZh" class="detail-section">
          <h2>{{ t('products.highlights') }}</h2>
          <p class="long-copy">
            {{ localizedText(locale, {
              vi: product.sellingPoints, en: product.sellingPointsEn,
              zh: product.sellingPointsZh
            }) }}
          </p>
        </section>
      </article>

      <section v-if="product" class="related-section" aria-labelledby="related-products-heading">
        <div class="related-heading">
          <div>
            <p class="related-eyebrow">{{ t('products.exploreMore') }}</p>
            <h2 id="related-products-heading">{{ t('products.related') }}</h2>
          </div>
          <router-link class="view-all-link" :to="{ name: 'products' }">
            {{ t('products.viewAll') }}
          </router-link>
        </div>

        <p v-if="relatedLoading" class="related-state" role="status">
          {{ t('products.relatedLoading') }}
        </p>
        <p v-else-if="relatedError" class="related-state related-error" role="alert">
          {{ relatedError }}
        </p>
        <p v-else-if="relatedProducts.length === 0" class="related-state">
          {{ t('products.relatedEmpty') }}
        </p>

        <div v-else class="related-grid">
          <article v-for="item in relatedProducts" :key="item.id" class="related-item">
            <router-link
              class="related-thumb"
              :to="{ name: 'product-detail', params: { slug: item.slug || String(item.id) } }"
            >
              <img
                v-if="item.thumbnailUrl && !failedRelatedImageIds.includes(item.id)"
                :src="item.thumbnailUrl"
                :alt="item.name"
                class="related-thumb-img"
                loading="lazy"
                @error="handleRelatedImageError($event, item.id)"
              />
              <span v-else class="image-placeholder" aria-hidden="true">Châu Giang</span>
            </router-link>

            <div class="related-info">
              <h3 class="related-name">
                <router-link
                  class="related-title"
                  :to="{ name: 'product-detail', params: { slug: item.slug || String(item.id) } }"
                >
                  {{ productName(item) }}
                </router-link>
              </h3>
              <p v-if="item.volume" class="related-volume">{{ item.volume }}</p>
            </div>
          </article>
        </div>
      </section>
    </div>

    <footerproductAPV />
    <Steps6make />

  </section>
</template>

<style scoped>
.specification-line {
  display: block;
}

.specification-line--title {
  font-weight: 700;
}

.product-detail-page {
  min-height: 65vh;
}

.detail-container {
  width: min(1600px, calc(100% - 40px));
  margin: 0 auto;
}

.detail-search {
  margin-bottom: 1.25rem;
}

.breadcrumbs {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.55rem;
  margin-bottom: 1.5rem;
  color: #728078;
  font-size: 0.9rem;
}

.breadcrumbs a {
  color: #08733c;
  text-decoration: none;
}

.breadcrumbs a:hover {
  text-decoration: underline;
}

.product-overview {
  display: grid;
  grid-template-columns: minmax(0, 0.9fr) minmax(0, 1.1fr);
  gap: clamp(1.5rem, 4vw, 3rem);
  align-items: start;
  padding: clamp(1.25rem, 3.5vw, 2.5rem);
  border: 1px solid #e4eae3;
  border-radius: 16px;
  background: #fff;
  box-shadow: 0 8px 24px rgba(27, 66, 39, 0.06);
}

.detail-media-column {
  position: relative;
  align-self: stretch;
  min-width: 0;
}

.detail-sticky-media {
  width: 100%;
}

.detail-image {
  position: relative;
  align-self: start;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 100%;
  aspect-ratio: 1 / 1;
  padding: 1rem;
  overflow: hidden;
  border-radius: 12px;
  z-index: 1;
}

.detail-image img {
  display: block;
  width: auto;
  height: auto;
  max-width: 100%;
  max-height: 100%;
  object-fit: contain;
  object-position: center center;
}

.product-image-gallery-frame {
  display: flex;
  min-height: 92px;
  gap: 8px;
  margin-top: 12px;
  padding: 10px;
  overflow-x: auto;
  justify-content: center;
  /* border: 1px solid #e1e9e1; */
  /* border-radius: 12px;
  background: #f7faf7; */
}

.product-image-gallery-frame button {
  flex: 0 0 70px;
  height: 70px;
  padding: 5px;
  border: 1px solid #d7e1d7;
  border-radius: 9px;
  background: #fff;
  cursor: pointer;
  transition: border-color .2s ease, transform .2s ease, box-shadow .2s ease;
}

.product-image-gallery-frame button:hover {
  transform: translateY(-2px);
}

.product-image-gallery-frame button.active {
  border: 2px solid #1f6a38;
  box-shadow: 0 0 0 2px rgba(31, 106, 56, .12);
}

.product-image-gallery-frame img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.product-gallery-image-enter-active,
.product-gallery-image-leave-active {
  transition: opacity .22s ease, transform .22s ease;
}

.product-gallery-image-enter-from {
  opacity: 0;
  transform: scale(.97);
}

.product-gallery-image-leave-to {
  opacity: 0;
  transform: scale(1.02);
}

.image-placeholder {
  color: #6a8b69;
  font-size: 1.25rem;
  font-weight: 700;
}

.featured-badge {
  position: absolute;
  top: 1rem;
  left: 1rem;
  padding: 0.4rem 0.75rem;
  border-radius: 20px;
  color: #fff;
  background: #e69b24;
  font-size: 0.8rem;
  font-weight: 700;
}

.overview-specs-container {
  min-width: 0;
}

.overview-specs {
  padding: clamp(1.25rem, 3vw, 2rem);
  border: 1px solid #d8e7d3;
  border-radius: 16px;
  background: linear-gradient(180deg, #f8fbf6 0%, #f1f7ed 100%);
  box-shadow: 0 8px 24px rgba(5, 115, 59, 0.06);
}

.overview-specs h1 {
  margin: 0.35rem 0 0.4rem;
  color: #1e3928;
  font-size: clamp(1.7rem, 3.4vw, 2.4rem);
  font-weight: 700;
  letter-spacing: normal;
}

.product-categories {
  margin: 0.35rem 0 1rem;
  color: #64746a;
  font-size: 0.9rem;
  line-height: 1.2;
}

.specs-panel {
  padding-top: 1rem;
  border-top: 1px solid #e4eae3;
}

.specs-panel h2 {
  margin: 0 0 0.65rem;
  color: #1e3928;
  font-size: 1.2rem;
  font-weight: 700;
}

.specification-list {
  margin: 0;
}

.detail-label {
  text-align: left;
}

.specification-row {
  display: grid;
  grid-template-columns: minmax(150px, 0.42fr) 1fr;
  gap: 0.85rem;
  padding: 0.7rem 0;
  border-bottom: 1px solid #edf1ed;
  text-align: left;
}

.specification-row:last-child {
  border-bottom: 0;
}

.specification-row dt {
  color: #718077;
  font-size: 0.92rem;
  font-weight: 600;
}

.specification-row dd {
  margin: 0;
  color: #293d30;
  font-size: 0.94rem;
  white-space: pre-line;
}

.overview-actions {
  margin-top: 1.35rem;
}

.primary-button {
  display: inline-flex;
  min-height: 44px;
  align-items: center;
  justify-content: center;
  padding: 0.65rem 1.15rem;
  border: 0;
  border-radius: 8px;
  color: #fff;
  background: #08733c;
  font: inherit;
  font-weight: 600;
  text-decoration: none;
  cursor: pointer;
}

.primary-button:hover {
  color: #fff;
  background: #075b36;
}

.detail-section {
  margin-top: 1.5rem;
  padding: clamp(1.25rem, 3vw, 2rem);
  border: 1px solid #e4eae3;
  border-radius: 14px;
  background: #fff;
}

.related-section {
  margin-top: clamp(2rem, 5vw, 3.5rem);
}

.related-heading {
  display: flex;
  align-items: end;
  justify-content: space-between;
  gap: 1rem;
  margin-bottom: 1.25rem;
}

.related-eyebrow {
  margin: 0 0 0.35rem;
  color: #718077;
  font-size: 0.78rem;
  font-weight: 700;
  letter-spacing: 0.12em;
}

.related-heading h2 {
  margin: 0;
  color: #1e3928;
  font-size: clamp(1.4rem, 3vw, 2rem);
  font-weight: 700;
}

.view-all-link {
  color: #08733c;
  font-size: 0.92rem;
  font-weight: 600;
  text-decoration: none;
  white-space: nowrap;
}

.view-all-link:hover,
.related-title:hover {
  color: #075b36;
  text-decoration: underline;
}

.related-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 1.5rem 1rem;
  align-items: start;
}

.related-item {
  display: flex;
  flex-direction: column;
  min-width: 0;
  border: 0;
  border-radius: 0;
  background: transparent;
  box-shadow: none;
}

.related-thumb {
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

.related-thumb-img {
  display: block;
  width: 100%;
  height: 100%;
  max-width: 100%;
  max-height: 100%;
  object-fit: contain;
  object-position: center;
  transition: transform 0.25s ease;
}

.related-item:hover .related-thumb-img {
  transform: scale(1.03);
}

.related-info {
  padding: 0.65rem 0.25rem 0;
  text-align: center;
}

.related-name {
  margin: 0 0 0.2rem;
  color: #1e3928;
  font-size: 0.98rem;
  font-weight: 700;
  line-height: 1.35;
}

.related-title {
  color: inherit;
  text-decoration: none;
}

.related-title:hover {
  color: #08733c;
}

.related-volume {
  margin: 0;
  color: #627268;
  font-size: 0.86rem;
  font-weight: 500;
}

.related-state {
  padding: 1.5rem;
  border-radius: 10px;
  color: #627268;
  background: #fff;
  text-align: center;
}

.related-error {
  color: #a5342b;
}

.detail-section h2 {
  margin: 0 0 0.85rem;
  color: #1e3928;
  font-size: 1.3rem;
  font-weight: 700;
}

.long-copy {
  margin: 0;
  color: #53645a;
  line-height: 1.8;
  white-space: pre-line;
}

.detail-state {
  padding: 3rem 1rem;
  border: 1px solid #e1e9e1;
  border-radius: 12px;
  color: #627268;
  background: #fff;
  text-align: center;
}

.detail-state h1 {
  margin: 0 0 0.5rem;
  color: #1e3928;
  font-size: 1.8rem;
  font-weight: 700;
  letter-spacing: normal;
}

.detail-state .primary-button {
  margin-top: 1rem;
}

.error-state {
  color: #a5342b;
}

@media (max-width: 1100px) {
  .related-grid {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}

@media (max-width: 820px) {
  .product-overview {
    grid-template-columns: 1fr;
  }

  .detail-media-column {
    align-self: auto;
  }

  .detail-image {
    position: static;
    max-height: 420px;
  }
}

@media (max-width: 760px) {
  .related-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 1rem 0.75rem;
  }

  .related-info {
    padding: 0.55rem 0.15rem 0;
  }
}

@media (max-width: 480px) {
  .detail-container {
    width: calc(100% - 28px);
  }

  .specification-row {
    grid-template-columns: 1fr;
    gap: 0.25rem;
  }

  .related-heading {
    align-items: flex-start;
    flex-direction: column;
  }

  .related-grid {
    grid-template-columns: 1fr;
  }
}

</style>