<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminPackagingKind } from '../shared/types'

const props = defineProps<{
  items: AdminPackagingKind[]
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminPackagingKind]
  delete: [item: AdminPackagingKind]
  refresh: []
}>()

const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return props.items
  return props.items.filter((item) =>
    [item.code, item.name, item.nameEn || '', item.nameZh || '', item.unit]
      .some((value) => value.toLowerCase().includes(query))
  )
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Thêm loại vỏ</button>
    </AdminPageToolbar>

    <p class="spec-hint">
      Loại vỏ dùng cho ô "Loại vỏ" ở mục Loại bao bì. Tên ghép thành tên bao bì (VD "Lon" → "Lon 330ml"),
      đơn vị dùng trong quy cách đóng thùng (VD "lon" → "24 lon/thùng"), theo ngôn ngữ đang xem.
    </p>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th>Tên (VI)</th>
            <th>Tên EN / ZH</th>
            <th>Đơn vị (VI / EN / ZH)</th>
            <th>Loại bao bì dùng</th>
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
            <td>{{ item.nameEn || '—' }} / {{ item.nameZh || '—' }}</td>
            <td>{{ item.unit }} / {{ item.unitEn || '—' }} / {{ item.unitZh || '—' }}</td>
            <td>{{ item.packagingTypeCount }}</td>
            <td class="actions">
              <button type="button" @click="emit('edit', item)">Sửa</button>
              <button type="button" class="danger-text" :disabled="item.packagingTypeCount > 0"
                :title="item.packagingTypeCount > 0 ? 'Đang có loại bao bì dùng loại vỏ này' : undefined"
                @click="emit('delete', item)">Xóa</button>
            </td>
          </tr>
          <tr v-if="!filteredItems.length">
            <td colspan="5" class="empty-state">Chưa có loại vỏ phù hợp.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} loại vỏ.</p>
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
