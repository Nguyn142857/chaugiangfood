<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminCertification } from '../shared/types'

const props = defineProps<{
  items: AdminCertification[]
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminCertification]
  delete: [item: AdminCertification]
  refresh: []
}>()

const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return props.items
  return props.items.filter((item) =>
    [item.certName, item.certCode, item.issuedBy || '', item.certificateNumber || '']
      .some((value) => value.toLowerCase().includes(query))
  )
})

function formatDate(value?: string | null) {
  if (!value) return '—'
  const [year, month, day] = value.split('-')
  return `${day}/${month}/${year}`
}

/** Chứng nhận đã hết hạn (ngày hiệu lực trước hôm nay). */
function isExpired(value?: string | null) {
  if (!value) return false
  return value < new Date().toISOString().slice(0, 10)
}
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">
        + Thêm chứng nhận
      </button>
    </AdminPageToolbar>

    <p class="certification-hint">
      Tải ảnh chứng nhận lên một lần ở đây. Khi sửa sản phẩm, chỉ cần tick chọn chứng nhận —
      không phải tải ảnh lại, giúp web và máy chủ nhẹ hơn.
    </p>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th>Ảnh</th>
            <th>Tên chứng nhận</th>
            <th>Đơn vị cấp</th>
            <th>Hiệu lực đến</th>
            <th>Sản phẩm dùng</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td>
              <img v-if="item.certificateUrl" loading="lazy" decoding="async" class="category-image-thumbnail"
                :src="item.certificateUrl" :alt="item.certName">
              <span v-else class="category-image-empty">Không có ảnh</span>
            </td>
            <td>
              <div class="text-cell">
                <strong>{{ item.certName }}</strong>
                <small>{{ item.certCode }}<template v-if="item.certificateNumber"> · Số {{ item.certificateNumber }}</template></small>
              </div>
            </td>
            <td>{{ item.issuedBy || '—' }}</td>
            <td>
              <span :class="{ 'expired-date': isExpired(item.validUntil) }">{{ formatDate(item.validUntil) }}</span>
              <small v-if="isExpired(item.validUntil)" class="expired-label">Đã hết hạn</small>
            </td>
            <td>{{ item.productCount }}</td>
            <td class="actions">
              <button type="button" @click="emit('edit', item)">Sửa</button>
              <button type="button" class="danger-text" @click="emit('delete', item)">Xóa</button>
            </td>
          </tr>
          <tr v-if="!filteredItems.length">
            <td colspan="6" class="empty-state">Chưa có chứng nhận phù hợp.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} chứng nhận.</p>
    </div>
  </section>
</template>

<style scoped>
.certification-hint {
  margin: 0 0 14px;
  color: #5f6f65;
  font-size: 13px;
}

.expired-date {
  color: #ac5148;
  font-weight: 700;
}

.expired-label {
  display: block;
  color: #ac5148;
  font-size: 11px;
}
</style>
