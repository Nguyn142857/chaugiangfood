<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPagePagination from '../shared/AdminPagePagination.vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import { statusLabel } from '../shared/utils'
import type { Product, ProductCategoryOption } from '../shared/types'

const props = defineProps<{
  items: Product[]
  categoryOptions: ProductCategoryOption[]
  selectedCategoryId: number | null
  loading: boolean
  totalElements: number
  currentPage: number
  totalPages: number
}>()

const emit = defineEmits<{
  add: []
  edit: [item: Product]
  delete: [item: Product]
  refresh: []
  pageChange: [page: number]
  categoryChange: [categoryId: number | null]
}>()

const searchQuery = ref('')
watch(() => props.currentPage, () => { searchQuery.value = '' })
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  return props.items.filter((item) => {
    if (props.selectedCategoryId !== null &&
      !item.categories?.some((category) => category.categoryId === props.selectedCategoryId)) {
      return false
    }
    if (!query) return true

    const categoryNames = (item.categories || []).flatMap((category) => {
      const option = props.categoryOptions.find((item) => item.id === category.categoryId)
      return option
        ? [option.name, option.nameEn || '', option.nameZh || '']
        : []
    })
    return [
      item.name, item.nameEn || '', item.nameZh || '',
      item.sku, item.slug, ...categoryNames
    ]
      .some((value) => value.toLowerCase().includes(query))
  })
})

function categoryLabels(item: Product) {
  return (item.categories || [])
    .map((category) =>
      props.categoryOptions.find((option) => option.id === category.categoryId)?.name
        || category.categoryName
    )
    .filter((name): name is string => Boolean(name))
    .join(', ')
}

function selectCategory(event: Event) {
  const value = (event.target as HTMLSelectElement).value
  emit('categoryChange', value ? Number(value) : null)
}
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Thêm sản phẩm</button>
    </AdminPageToolbar>
    <label class="product-category-filter">
      Lọc theo danh mục
      <select :value="selectedCategoryId ?? ''" @change="selectCategory">
        <option value="">Tất cả danh mục</option>
        <option v-for="category in categoryOptions" :key="category.id" :value="category.id">
          {{ category.name }}
        </option>
      </select>
    </label>
    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead><tr><th>Sản phẩm</th><th>Mã SKU</th><th>Trạng thái</th><th></th></tr></thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td>
              <div class="item-cell">
                <img loading="lazy" decoding="async" v-if="item.thumbnailUrl || item.additionalImageUrls?.[0]"
                  :src="item.thumbnailUrl || item.additionalImageUrls?.[0]" alt="">
                <span>
                  <strong>{{ item.name }}</strong>
                  <small v-if="item.nameEn">{{ item.nameEn }}</small>
                  <small v-if="item.nameZh">{{ item.nameZh }}</small>
                  <small>{{ item.slug }}</small>
                  <small v-if="categoryLabels(item)">{{ categoryLabels(item) }}</small>
                </span>
              </div>
            </td>
            <td>{{ item.sku }}</td>
            <td><span class="status-pill" :class="item.status.toLowerCase()">{{ statusLabel(item.status) }}</span></td>
            <td class="actions"><button type="button" @click="emit('edit', item)">Sửa</button><button type="button" class="danger-text" @click="emit('delete', item)">Xóa</button></td>
          </tr>
          <tr v-if="!filteredItems.length"><td colspan="4" class="empty-state">Chưa có sản phẩm phù hợp.</td></tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} / {{ totalElements }} sản phẩm.</p>
    </div>
    <AdminPagePagination :current-page="currentPage" :total-pages="totalPages" @change="emit('pageChange', $event)" />
  </section>
</template>

<style scoped>
.product-category-filter {
  display: flex;
  align-items: center;
  gap: 10px;
  margin: 0 0 16px;
  color: #536359;
  font-size: 13px;
  font-weight: 600;
}

.product-category-filter select {
  min-width: 220px;
  padding: 9px 12px;
  border: 1px solid #dce5dd;
  border-radius: 8px;
  background: #fff;
  color: #26372d;
  font: inherit;
}
</style>
