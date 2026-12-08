<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPagePagination from '../components/AdminPagePagination.vue'
import AdminPageToolbar from '../components/AdminPageToolbar.vue'
import { statusLabel } from '../utils'
import type { Product } from '../types'

const props = defineProps<{
  items: Product[]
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
}>()

const searchQuery = ref('')
watch(() => props.currentPage, () => { searchQuery.value = '' })
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  return query
    ? props.items.filter((item) =>
        [item.name, item.sku, item.slug].some((value) => value.toLowerCase().includes(query))
      )
    : props.items
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Thêm sản phẩm</button>
    </AdminPageToolbar>
    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead><tr><th>Sản phẩm</th><th>Mã SKU</th><th>Giá</th><th>Tồn kho</th><th>Trạng thái</th><th></th></tr></thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td><div class="item-cell"><img v-if="item.thumbnailUrl" :src="item.thumbnailUrl" alt=""><span><strong>{{ item.name }}</strong><small>{{ item.slug }}</small></span></div></td>
            <td>{{ item.sku }}</td>
            <td>{{ item.price == null ? '—' : new Intl.NumberFormat('vi-VN').format(item.price) + ' đ' }}</td>
            <td>{{ item.stockQuantity }}</td>
            <td><span class="status-pill" :class="item.status.toLowerCase()">{{ statusLabel(item.status) }}</span></td>
            <td class="actions"><button type="button" @click="emit('edit', item)">Sửa</button><button type="button" class="danger-text" @click="emit('delete', item)">Xóa</button></td>
          </tr>
          <tr v-if="!filteredItems.length"><td colspan="6" class="empty-state">Chưa có sản phẩm phù hợp.</td></tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} / {{ totalElements }} sản phẩm.</p>
    </div>
    <AdminPagePagination :current-page="currentPage" :total-pages="totalPages" @change="emit('pageChange', $event)" />
  </section>
</template>
