<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPagePagination from '../shared/AdminPagePagination.vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import { formatDate, statusLabel } from '../shared/utils'
import type { Contact } from '../shared/types'

const props = defineProps<{
  items: Contact[]
  loading: boolean
  currentPage: number
  totalPages: number
}>()

const emit = defineEmits<{
  open: [item: Contact]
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
        [String(item.id), item.fullName, item.email || '', item.phone, item.subject || '', item.supportInfo]
          .some((value) => value.toLowerCase().includes(query))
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
        <thead><tr><th>Khách hàng</th><th>Liên hệ</th><th>Nội dung</th><th>Ngày gửi</th><th>Trạng thái</th></tr></thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id" class="clickable-row" @click="emit('open', item)">
            <td><div class="text-cell"><strong>{{ item.fullName }}</strong><small>#{{ item.id }} · {{ item.subject || 'Không có tiêu đề' }}</small></div></td>
            <td>{{ item.email || item.phone }}<small v-if="item.email" class="subline">{{ item.phone }}</small></td>
            <td class="message-preview">{{ item.supportInfo }}</td>
            <td>{{ formatDate(item.sentAt) }}</td>
            <td><span class="status-pill" :class="item.status.toLowerCase()">{{ statusLabel(item.status) }}</span></td>
          </tr>
          <tr v-if="!filteredItems.length"><td colspan="5" class="empty-state">{{ searchQuery ? 'Không tìm thấy liên hệ phù hợp.' : 'Chưa có phản hồi khách hàng.' }}</td></tr>
        </tbody>
      </table>
      <p class="table-footnote">Chọn một liên hệ để đọc đầy đủ nội dung và cập nhật phản hồi.</p>
    </div>
    <AdminPagePagination :current-page="currentPage" :total-pages="totalPages" @change="emit('pageChange', $event)" />
  </section>
</template>
