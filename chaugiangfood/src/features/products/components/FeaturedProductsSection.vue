<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const { locale } = useI18n()

interface CategoryItem {
  id: number
  name: string
  nameEn: string | null
  imageUrl: string | null
  sortOrder: number | null
}

function isCategoryItem(value: unknown): value is CategoryItem {
  if (typeof value !== 'object' || value === null) return false
  return 'id' in value
    && typeof value.id === 'number'
    && 'name' in value
    && typeof value.name === 'string'
    && 'nameEn' in value
    && (typeof value.nameEn === 'string' || value.nameEn === null)
    && 'imageUrl' in value
    && (typeof value.imageUrl === 'string' || value.imageUrl === null)
    && 'sortOrder' in value
    && (typeof value.sortOrder === 'number' || value.sortOrder === null)
}

function resolveCategoryImageUrl(url: string | null) {
  if (!url?.trim()) return null
  const imageUrl = url.trim()
  if (/^https?:\/\//i.test(imageUrl)) return imageUrl

  const normalizedUrl = imageUrl.startsWith('uploads/') ? `/${imageUrl}` : imageUrl
  return normalizedUrl.startsWith('/uploads/')
    ? `${apiBaseUrl}${normalizedUrl}`
    : normalizedUrl
}

const categoryItems = ref<CategoryItem[]>([])
const categoryLoading = ref(false)
const categoryError = ref('')
const failedCategoryImageIds = ref<number[]>([])
let categoryController: AbortController | null = null

async function loadCategoryItems() {
  categoryController?.abort()
  const controller = new AbortController()
  categoryController = controller
  categoryLoading.value = true
  categoryError.value = ''

  try {
    const response = await fetch(`${apiBaseUrl}/api/categories`, { signal: controller.signal })
    if (!response.ok) {
      throw new Error(`Không thể tải danh mục sản phẩm (HTTP ${response.status}).`)
    }

    const result: unknown = await response.json()
    if (!Array.isArray(result) || !result.every(isCategoryItem)) {
      throw new Error('Dữ liệu danh mục sản phẩm không hợp lệ.')
    }

    categoryItems.value = result
      .sort((first, second) => (first.sortOrder ?? 0) - (second.sortOrder ?? 0))
      .slice(0, 12)
      .map((category) => ({
        ...category,
        imageUrl: resolveCategoryImageUrl(category.imageUrl)
      }))
    failedCategoryImageIds.value = []
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    categoryError.value = requestError instanceof Error
      ? requestError.message
      : 'Đã xảy ra lỗi khi tải danh mục sản phẩm.'
  } finally {
    if (categoryController === controller) categoryLoading.value = false
  }
}

function handleCategoryImageError(categoryId: number) {
  if (!failedCategoryImageIds.value.includes(categoryId)) {
    failedCategoryImageIds.value.push(categoryId)
  }
}

onMounted(() => {
  void loadCategoryItems()
})

onUnmounted(() => {
  categoryController?.abort()
})
</script>

<template>
  <section id="featured-products" class="products-section section-padding">
    <div class="container">
      <p v-if="categoryLoading" class="category-load-state" role="status">
        Đang tải danh mục sản phẩm...
      </p>
      <p v-else-if="categoryError" class="category-load-state category-load-state--error" role="alert">
        {{ categoryError }}
        <button type="button" @click="loadCategoryItems">Thử lại</button>
      </p>
      <p v-else-if="categoryItems.length === 0" class="category-load-state" role="status">
        Chưa có danh mục sản phẩm.
      </p>

      <div v-else class="category-grid">
        <article v-for="category in categoryItems" :key="category.id" class="category-card">
          <img
            v-if="category.imageUrl && !failedCategoryImageIds.includes(category.id)"
            :src="category.imageUrl"
            :alt="locale === 'en' && category.nameEn ? category.nameEn : category.name"
            loading="lazy"
            @error="handleCategoryImageError(category.id)"
          />
          <div v-else class="category-image-placeholder" aria-hidden="true">CG FOOD</div>
          <div class="category-overlay">
            <h3>{{ locale === 'en' && category.nameEn ? category.nameEn : category.name }}</h3>
          </div>
        </article>
      </div>
    </div>
  </section>
</template>

<style scoped>
.products-section {
  --green: #05733b;
  --muted: #587063;
  --paper: #fff;
  width: 100%;
  padding: 0 0 24px;
  background: var(--paper);
}

.container {
  width: min(1440px, calc(100% - 48px));
  max-width: 1440px;
  margin: 0 auto;
}

.category-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 22px;
}

.category-load-state {
  margin: 0;
  color: var(--muted);
  text-align: center;
}

.category-load-state--error {
  color: #a52c2c;
}

.category-load-state button {
  margin-left: 8px;
  padding: 4px 10px;
  border: 1px solid currentColor;
  border-radius: 999px;
  background: transparent;
  color: inherit;
  font: inherit;
  font-weight: 700;
  cursor: pointer;
}

.category-card {
  position: relative;
  aspect-ratio: 1 / 1;
  overflow: hidden;
  border: 1px solid #dbe8db;
  border-radius: 20px;
  background: #edf3e9;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.category-card:hover {
  transform: translateY(-6px);
  box-shadow: 0 18px 36px rgba(5, 115, 59, 0.12);
}

.category-card img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.45s ease;
}

.category-image-placeholder {
  display: grid;
  width: 100%;
  height: 100%;
  place-items: center;
  background: linear-gradient(145deg, #f3f8ed, #e1efda);
  color: var(--green);
  font-size: 1.1rem;
  font-weight: 800;
  letter-spacing: 0.16em;
}

.category-card:hover img {
  transform: scale(1.06);
}

.category-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: flex-end;
  padding: 22px;
  color: #ffffff;
  background: linear-gradient(to top, rgba(7, 52, 30, 0.88), rgba(7, 52, 30, 0) 72%);
  opacity: 0;
  text-align: center;
  transform: translateY(12px);
  transition: opacity 0.3s ease, transform 0.3s ease;
}

.category-card:hover .category-overlay {
  opacity: 1;
  transform: translateY(0);
}

.category-overlay h3 {
  margin: 0;
  color: #ffffff;
  font-size: 1.2rem;
  font-weight: 800;
  line-height: 1.25;
}

@media (max-width: 991.98px) {
  .products-section {
    padding-bottom: 72px;
  }

  .category-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 575.98px) {
  .products-section {
    padding-bottom: 56px;
  }

  .category-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 12px;
  }

  .category-overlay {
    padding: 14px;
  }

  .category-overlay h3 {
    font-size: 0.95rem;
  }
}
</style>
