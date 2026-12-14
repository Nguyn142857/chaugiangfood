<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPagePagination from '../shared/AdminPagePagination.vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import { statusLabel } from '../shared/utils'
import type { Recruitment } from '../shared/types'

const props = defineProps<{
  items: Recruitment[]
  loading: boolean
  totalElements: number
  currentPage: number
  totalPages: number
}>()

const emit = defineEmits<{
  add: []
  edit: [item: Recruitment]
  close: [item: Recruitment]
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
        [item.positionName, item.positionCode].some((value) => value.toLowerCase().includes(query))
      )
    : props.items
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Tạo vị trí</button>
    </AdminPageToolbar>
    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead><tr><th>Vị trí</th><th>Mã</th><th>Hình thức</th><th>Hạn nộp</th><th>Trạng thái</th><th></th></tr></thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td><div class="text-cell"><strong>{{ item.positionName }}</strong><small>{{ item.department || 'Chưa phân phòng ban' }}</small></div></td>
            <td>{{ item.positionCode }}</td>
            <td>{{ item.employmentType.replace('_', ' ') }}</td>
            <td>{{ item.deadline || '—' }}</td>
            <td><span class="status-pill" :class="item.status.toLowerCase()">{{ statusLabel(item.status) }}</span></td>
            <td class="actions"><button type="button" @click="emit('edit', item)">Sửa</button><button v-if="item.status !== 'CLOSED'" type="button" class="danger-text" @click="emit('close', item)">Đóng</button></td>
          </tr>
          <tr v-if="!filteredItems.length"><td colspan="6" class="empty-state">Chưa có vị trí phù hợp.</td></tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} / {{ totalElements }} vị trí. Đóng vị trí sẽ không xóa hồ sơ đã nhận.</p>
    </div>
    <AdminPagePagination :current-page="currentPage" :total-pages="totalPages" @change="emit('pageChange', $event)" />
  </section>
</template>
