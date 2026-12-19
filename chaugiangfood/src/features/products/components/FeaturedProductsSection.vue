<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { resolveUploadUrl } from '../../../services/api'
import { getProductCategories } from '../../../services/categories'
import { localizedText } from '../../../utils/localizedContent'
import { productCategoryRoute } from '../utils/categoryRoute'

const { locale } = useI18n()
const route = useRoute()

interface CategoryItem {
  id: number
  slug?: string | null
  name: string
  nameEn?: string | null
  nameZh?: string | null
  imageUrl: string | null
  sortOrder: number | null
}

function isCategoryItem(value: unknown): value is CategoryItem {
  if (typeof value !== 'object' || value === null) return false
  return 'id' in value
    && typeof value.id === 'number'
    && (!('slug' in value) || typeof value.slug === 'string' || value.slug === null)
    && 'name' in value
    && typeof value.name === 'string'
    && 'nameEn' in value
    && (typeof value.nameEn === 'string' || value.nameEn === null)
    && (!('nameZh' in value) || typeof value.nameZh === 'string' || value.nameZh === null)
    && 'imageUrl' in value
    && (typeof value.imageUrl === 'string' || value.imageUrl === null)
    && 'sortOrder' in value
    && (typeof value.sortOrder === 'number' || value.sortOrder === null)
}

const resolveCategoryImageUrl = (url: string | null) => resolveUploadUrl(url)

function categoryName(category: CategoryItem) {
  return localizedText(locale.value, {
    vi: category.name,
    en: category.nameEn,
    zh: category.nameZh
  })
}

function categoryRoute(category: CategoryItem) {
  return {
    ...productCategoryRoute(category),
    query: route.query.lang ? { lang: route.query.lang } : {}
  }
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
    const result: unknown = await getProductCategories<unknown>(
      controller.signal,
      'Không thể tải danh mục sản phẩm'
    )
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
        <RouterLink
          v-for="category in categoryItems"
          :key="category.id"
          :to="categoryRoute(category)"
          class="category-card"
          :aria-label="categoryName(category)"
        >
          <img
            v-if="category.imageUrl && !failedCategoryImageIds.includes(category.id)"
            :src="category.imageUrl"
            :alt="categoryName(category)"
            loading="lazy"
            @error="handleCategoryImageError(category.id)"
          />
          <div v-else class="category-image-placeholder" aria-hidden="true">CG FOOD</div>
          <div class="category-overlay">
            <h3>{{ categoryName(category) }}</h3>
          </div>
        </RouterLink>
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
  display: block;
  aspect-ratio: 1 / 1;
  overflow: hidden;
  border: 1px solid #dbe8db;
  border-radius: 20px;
  background: #edf3e9;
  color: inherit;
  text-decoration: none;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.category-card:hover,
.category-card:focus-visible {
  transform: translateY(-6px);
  box-shadow: 0 18px 36px rgba(5, 115, 59, 0.12);
}

.category-card:focus-visible {
  outline: 2px solid var(--green);
  outline-offset: 3px;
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

.category-card:hover img,
.category-card:focus-visible img {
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

.category-card:hover .category-overlay,
.category-card:focus-visible .category-overlay {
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