<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminProductionModel } from '../shared/types'

const props = defineProps<{
  items: AdminProductionModel[]
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminProductionModel]
  delete: [item: AdminProductionModel]
  refresh: []
}>()

const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return props.items
  return props.items.filter((item) =>
    [item.code, item.name, item.nameEn || '', item.nameZh || ''].some((value) => value.toLowerCase().includes(query))
  )
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Thêm nguyên liệu</button>
    </AdminPageToolbar>

    <p class="spec-hint">Danh sách cho ô "Nguyên liệu" ở form sản phẩm; trang sản phẩm hiện tên theo ngôn ngữ đang xem.</p>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th>Tên (VI)</th>
            <th>Tên tiếng Anh</th>
            <th>Tên tiếng Trung</th>
            <th>Sản phẩm dùng</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td>
              <div class="text-cell">
                <strong>{{ item.name }}</strong>
                <small>{{ item.code }}</small>
              </div>
            </td>
            <td>{{ item.nameEn || '—' }}</td>
            <td>{{ item.nameZh || '—' }}</td>
            <td>{{ item.productCount }}</td>
            <td class="actions">
              <button type="button" @click="emit('edit', item)">Sửa</button>
              <button type="button" class="danger-text" :disabled="item.productCount > 0"
                :title="item.productCount > 0 ? 'Đang có sản phẩm dùng' : undefined"
                @click="emit('delete', item)">Xóa</button>
            </td>
          </tr>
          <tr v-if="!filteredItems.length">
            <td colspan="5" class="empty-state">Chưa có nguyên liệu phù hợp.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} nguyên liệu.</p>
    </div>
  </section>
</template>

<style scoped>
.spec-hint {
  margin: 0 0 14px;
  color: #5f6f65;
  font-size: 13px;
}

.actions button:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
</style>
