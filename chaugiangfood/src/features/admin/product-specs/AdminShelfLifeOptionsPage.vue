<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminShelfLifeOption } from '../shared/types'

const props = defineProps<{
  items: AdminShelfLifeOption[]
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminShelfLifeOption]
  delete: [item: AdminShelfLifeOption]
  refresh: []
}>()

const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })
const filteredItems = computed(() => {
  const query = searchQuery.value.trim()
  return query ? props.items.filter((item) => String(item.months).includes(query)) : props.items
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Thêm mốc hạn sử dụng</button>
    </AdminPageToolbar>

    <p class="spec-hint">
      Danh sách cho ô "Hạn sử dụng" ở form sản phẩm. Sửa số tháng của một mốc thì các sản phẩm đang dùng mốc đó
      được cập nhật theo.
    </p>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th>Hạn sử dụng</th>
            <th>Sản phẩm dùng</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td><strong>{{ item.months }} tháng</strong></td>
            <td>{{ item.productCount }}</td>
            <td class="actions">
              <button type="button" @click="emit('edit', item)">Sửa</button>
              <button type="button" class="danger-text" :disabled="item.productCount > 0"
                :title="item.productCount > 0 ? 'Đang có sản phẩm dùng' : undefined"
                @click="emit('delete', item)">Xóa</button>
            </td>
          </tr>
          <tr v-if="!filteredItems.length">
            <td colspan="3" class="empty-state">Chưa có mốc hạn sử dụng.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} mốc hạn sử dụng.</p>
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
