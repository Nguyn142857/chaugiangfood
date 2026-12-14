<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPagePagination from '../shared/AdminPagePagination.vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import { formatDate, statusLabel } from '../shared/utils'
import type { Applicant } from '../shared/types'

const props = defineProps<{
  items: Applicant[]
  loading: boolean
  currentPage: number
  totalPages: number
}>()

const emit = defineEmits<{
  open: [item: Applicant]
  downloadCv: [item: Applicant]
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
        [item.fullName, item.email, item.phone].some((value) => value.toLowerCase().includes(query))
      )
    : props.items
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')" />
    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead><tr><th>Ứng viên</th><th>Liên hệ</th><th>Vị trí</th><th>Ngày nhận</th><th>Trạng thái</th><th>Hồ sơ</th></tr></thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id" class="clickable-row" @click="emit('open', item)">
            <td><div class="text-cell"><strong>{{ item.fullName }}</strong><small>{{ item.email }}</small></div></td>
            <td>{{ item.phone }}</td>
            <td>#{{ item.recruitmentId }}</td>
            <td>{{ formatDate(item.appliedAt) }}</td>
            <td><span class="status-pill" :class="item.status.toLowerCase()">{{ statusLabel(item.status) }}</span></td>
            <td><button v-if="item.hasCv" type="button" class="table-link" @click.stop="emit('downloadCv', item)">Tải CV</button><span v-else class="muted">Chưa đính kèm</span></td>
          </tr>
          <tr v-if="!filteredItems.length"><td colspan="6" class="empty-state">Chưa có hồ sơ ứng tuyển.</td></tr>
        </tbody>
      </table>
      <p class="table-footnote">Chọn một hồ sơ để xem chi tiết và cập nhật trạng thái.</p>
    </div>
    <AdminPagePagination :current-page="currentPage" :total-pages="totalPages" @change="emit('pageChange', $event)" />
  </section>
</template>
