<script setup lang="ts">
import { computed, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'

interface Product {
  id: number
  sku: string
  name: string
  nameEn: string | null
  slug: string
  shortDescription: string | null
  shortDescriptionEn: string | null
  description: string | null
  descriptionEn: string | null
  price: number | null
  stockQuantity: number
  manufacturer: string | null
  rawMaterials: string | null
  rawMaterialsEn: string | null
  volume: string | null
  packingSpecification: string | null
  safetyCertificate: string | null
  placeOfOrigin: string | null
  shelfLife: string | null
  salesLocations: string | null
  sellingPoints: string | null
  sellingPointsEn: string | null
  paymentTerms: string | null
  moq: string | null
  thumbnailUrl: string | null
  isFeatured: boolean
  categories?: ProductCategory[]
}

interface ProductCategory {
  categoryId: number
  categoryName: string | null
  categoryNameEn: string | null
  isPrimary: boolean
}

const route = useRoute()
const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const product = ref<Product | null>(null)
const loading = ref(true)
const error = ref('')
const notFound = ref(false)
let controller: AbortController | null = null

const slug = computed(() => String(route.params.slug ?? ''))
function categoryLabels(categories?: ProductCategory[]) {
  return (categories || [])
    .map((category) => [category.categoryName, category.categoryNameEn].filter(Boolean).join(' / '))
    .filter(Boolean)
    .join(', ')
}

const detailRows = computed(() => {
  if (!product.value) return []
  return [
    { label: 'Nhà sản xuất', value: product.value.manufacturer },
    { label: 'Nguyên liệu', value: product.value.rawMaterials },
    { label: 'Dung tích / khối lượng', value: product.value.volume },
    { label: 'Quy cách đóng gói', value: product.value.packingSpecification },
    { label: 'Chứng nhận an toàn', value: product.value.safetyCertificate },
    { label: 'Xuất xứ', value: product.value.placeOfOrigin },
    { label: 'Hạn sử dụng', value: product.value.shelfLife },
    { label: 'Địa điểm bán', value: product.value.salesLocations },
    { label: 'Số lượng đặt hàng tối thiểu', value: product.value.moq },
    { label: 'Điều khoản thanh toán', value: product.value.paymentTerms }
  ].filter((item): item is { label: string; value: string } => Boolean(item.value))
})

const formatPrice = (price: number | null) => {
  if (price === null) return 'Liên hệ để biết giá'
  return new Intl.NumberFormat('vi-VN', {
    style: 'currency',
    currency: 'VND',
    maximumFractionDigits: 0
  }).format(price)
}

async function loadProduct(currentSlug: string) {
  controller?.abort()
  const requestController = new AbortController()
  controller = requestController
  product.value = null
  loading.value = true
  error.value = ''
  notFound.value = false

  try {
    const response = await fetch(
      `${apiBaseUrl}/api/products/slug/${encodeURIComponent(currentSlug)}`,
      { signal: requestController.signal }
    )
    if (response.status === 404) {
      notFound.value = true
      return
    }
    if (!response.ok) {
      throw new Error(`Không thể tải thông tin sản phẩm (HTTP ${response.status}).`)
    }
    product.value = (await response.json()) as Product
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    error.value = requestError instanceof Error
      ? requestError.message
      : 'Đã xảy ra lỗi khi tải thông tin sản phẩm.'
  } finally {
    if (controller === requestController) loading.value = false
  }
}

function retry() {
  void loadProduct(slug.value)
}

watch(slug, (value) => {
  if (value) void loadProduct(value)
}, { immediate: true })

onUnmounted(() => controller?.abort())
</script>

<template>
  <section class="product-detail-page">
    <div class="detail-container">
      <nav class="breadcrumbs" aria-label="Điều hướng">
        <router-link :to="{ name: 'products2' }">Sản phẩm</router-link>
        <span v-if="product" aria-hidden="true">/</span>
        <span v-if="product" aria-current="page">{{ product.name }}</span>
      </nav>

      <div v-if="loading" class="detail-state" role="status">Đang tải thông tin sản phẩm...</div>

      <div v-else-if="error" class="detail-state error-state" role="alert">
        <p>{{ error }}</p>
        <button type="button" class="primary-button" @click="retry">Thử lại</button>
      </div>

      <div v-else-if="notFound || !product" class="detail-state">
        <h1>Không tìm thấy sản phẩm</h1>
        <p>Sản phẩm có thể đã bị gỡ hoặc đường dẫn không còn hợp lệ.</p>
        <router-link class="primary-button" :to="{ name: 'products' }">
          Quay lại danh sách sản phẩm
        </router-link>
      </div>

      <article v-else class="product-detail">
        <section class="product-overview">
          <div class="detail-image">
            <img v-if="product.thumbnailUrl" :src="product.thumbnailUrl" :alt="product.name">
            <div v-else class="image-placeholder" aria-hidden="true">Châu Giang</div>
            <span v-if="product.isFeatured" class="featured-badge">Sản phẩm nổi bật</span>
          </div>

          <div class="overview-copy">
            <p class="product-sku">Mã sản phẩm: {{ product.sku }}</p>
            <h1>{{ product.name }}</h1>
            <p v-if="product.nameEn" class="english-name">{{ product.nameEn }}</p>
            <p v-if="categoryLabels(product.categories)" class="product-categories">
              {{ categoryLabels(product.categories) }}
            </p>
            <p v-if="product.shortDescription" class="short-description">
              {{ product.shortDescription }}
            </p>
            <p v-else-if="product.shortDescriptionEn" class="short-description">
              {{ product.shortDescriptionEn }}
            </p>
            <p class="price">{{ formatPrice(product.price) }}</p>
            <p class="availability">
              {{ product.stockQuantity > 0 ? 'Sẵn sàng cung ứng' : 'Vui lòng liên hệ để kiểm tra hàng' }}
            </p>
            <router-link class="primary-button" to="/contact">Liên hệ tư vấn</router-link>
          </div>
        </section>

        <section v-if="product.description || product.descriptionEn" class="detail-section">
          <h2>Thông tin sản phẩm</h2>
          <p class="long-copy">{{ product.description || product.descriptionEn }}</p>
        </section>

        <section v-if="detailRows.length" class="detail-section">
          <h2>Thông số chi tiết</h2>
          <dl class="specification-list">
            <div v-for="row in detailRows" :key="row.label" class="specification-row">
              <dt>{{ row.label }}</dt>
              <dd>{{ row.value }}</dd>
            </div>
          </dl>
        </section>

        <section v-if="product.sellingPoints || product.sellingPointsEn" class="detail-section">
          <h2>Điểm nổi bật</h2>
          <p class="long-copy">{{ product.sellingPoints || product.sellingPointsEn }}</p>
        </section>
      </article>
    </div>
  </section>
</template>

<style scoped>
.product-detail-page {
  min-height: 65vh;
  padding: 1.5rem 0 4rem;
  color: #23332a;
  background: #f8faf7;
}

.detail-container {
  width: min(1120px, calc(100% - 40px));
  margin: 0 auto;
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

.product-categories {
  margin: 0.35rem 0 0.75rem;
  color: #64746a;
  font-size: 0.9rem;
}

.product-overview {
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 0.9fr);
  gap: clamp(1.5rem, 5vw, 4rem);
  align-items: center;
  padding: clamp(1.25rem, 4vw, 3rem);
  border: 1px solid #e4eae3;
  border-radius: 16px;
  background: #fff;
  box-shadow: 0 8px 24px rgba(27, 66, 39, 0.06);
}

.detail-image {
  position: relative;
  display: grid;
  aspect-ratio: 1 / 1;
  place-items: center;
  overflow: hidden;
  border-radius: 12px;
  background: #edf4e9;
}

.detail-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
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

.overview-copy h1 {
  margin: 0.35rem 0 0.5rem;
  color: #1e3928;
  font-size: clamp(1.8rem, 4vw, 2.7rem);
  font-weight: 700;
  letter-spacing: normal;
  line-height: 1.2;
}

.product-sku,
.english-name {
  color: #718077;
  font-size: 0.9rem;
}

.short-description {
  margin-top: 1.25rem;
  color: #53645a;
  line-height: 1.7;
}

.price {
  margin-top: 1.5rem;
  color: #08733c;
  font-size: 1.4rem;
  font-weight: 700;
}

.availability {
  margin: 0.35rem 0 1.25rem;
  color: #718077;
  font-size: 0.92rem;
}

.primary-button {
  display: inline-flex;
  min-height: 44px;
  align-items: center;
  justify-content: center;
  padding: 0.65rem 1rem;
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

.detail-section h2 {
  margin: 0 0 1rem;
  color: #1e3928;
  font-size: 1.35rem;
  font-weight: 700;
}

.long-copy {
  color: #53645a;
  line-height: 1.8;
  white-space: pre-line;
}

.specification-list {
  margin: 0;
}

.specification-row {
  display: grid;
  grid-template-columns: minmax(170px, 0.4fr) 1fr;
  gap: 1rem;
  padding: 0.85rem 0;
  border-bottom: 1px solid #edf1ed;
}

.specification-row:last-child {
  border-bottom: 0;
}

.specification-row dt {
  color: #718077;
  font-weight: 500;
}

.specification-row dd {
  margin: 0;
  color: #293d30;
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

@media (max-width: 760px) {
  .product-overview {
    grid-template-columns: 1fr;
  }

  .detail-image {
    max-height: 440px;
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
}
</style>
