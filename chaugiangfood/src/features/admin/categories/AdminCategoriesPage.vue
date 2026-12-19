<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminCategory } from '../shared/types'

const props = defineProps<{
  items: AdminCategory[]
  kind: 'product' | 'news'
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminCategory]
  delete: [item: AdminCategory]
  refresh: []
}>()

const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return props.items
  return props.items.filter((item) =>
    [item.name, item.nameEn || '', item.nameZh || '', item.slug]
      .some((value) => value.toLowerCase().includes(query))
  )
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">
        + Thêm danh mục
      </button>
    </AdminPageToolbar>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th v-if="kind === 'product'">Ảnh</th>
            <th>Tên danh mục</th>
            <th>Slug</th>
            <th>Thứ tự</th>
            <th>Trạng thái</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td v-if="kind === 'product'">
              <img loading="lazy" decoding="async" v-if="item.imageUrl" class="category-image-thumbnail" :src="item.imageUrl" :alt="item.name">
              <span v-else class="category-image-empty">Không có ảnh</span>
            </td>
            <td>
              <div class="text-cell">
                <strong>{{ item.name }}</strong>
                <small v-if="item.nameEn">{{ item.nameEn }}</small>
                <small v-if="item.nameZh">{{ item.nameZh }}</small>
              </div>
            </td>
            <td>{{ item.slug }}</td>
            <td>{{ item.sortOrder }}</td>
            <td>
              <span class="status-pill" :class="item.active ? 'active' : 'inactive'">
                {{ item.active ? 'Hoạt động' : 'Tạm ẩn' }}
              </span>
            </td>
            <td class="actions">
              <button type="button" @click="emit('edit', item)">Sửa</button>
              <button type="button" class="danger-text" @click="emit('delete', item)">Xóa</button>
            </td>
          </tr>
          <tr v-if="!filteredItems.length">
            <td :colspan="kind === 'product' ? 6 : 5" class="empty-state">Chưa có danh mục phù hợp.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} danh mục.</p>
    </div>
  </section>
</template>
