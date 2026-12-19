<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPagePagination from '../shared/AdminPagePagination.vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import { statusLabel } from '../shared/utils'
import type { Article } from '../shared/types'
import { newsContentTypeName } from '../../news/newsContentTypes'

const props = defineProps<{
  items: Article[]
  loading: boolean
  totalElements: number
  currentPage: number
  totalPages: number
}>()

const emit = defineEmits<{
  add: []
  edit: [item: Article]
  archive: [item: Article]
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
      [
        item.title, item.titleEn || '', item.titleZh || '', item.slug
      ].some((value) => value.toLowerCase().includes(query))
      )
    : props.items
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Tạo bài viết</button>
    </AdminPageToolbar>
    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead><tr><th>Tiêu đề</th><th>Loại</th><th>Trạng thái</th><th>Nổi bật</th><th></th></tr></thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td>
              <div class="text-cell">
                <strong>{{ item.title }}</strong>
                <small v-if="item.titleEn">{{ item.titleEn }}</small>
                <small v-if="item.titleZh">{{ item.titleZh }}</small>
                <small>/{{ item.slug }}</small>
              </div>
            </td>
            <td>{{ newsContentTypeName(item.eventType, 'vi') }}</td>
            <td><span class="status-pill" :class="item.status.toLowerCase()">{{ statusLabel(item.status) }}</span></td>
            <td>{{ item.featured ? 'Có' : 'Không' }}</td>
            <td class="actions"><button type="button" @click="emit('edit', item)">Sửa</button><button type="button" class="danger-text" @click="emit('archive', item)">Lưu trữ</button></td>
          </tr>
          <tr v-if="!filteredItems.length"><td colspan="5" class="empty-state">Chưa có bài viết phù hợp.</td></tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} / {{ totalElements }} bài viết.</p>
    </div>
    <AdminPagePagination :current-page="currentPage" :total-pages="totalPages" @change="emit('pageChange', $event)" />
  </section>
</template>
