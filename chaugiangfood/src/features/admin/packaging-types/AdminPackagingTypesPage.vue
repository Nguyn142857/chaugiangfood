<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminPackagingType } from '../shared/types'
import { hasContainerSpec, packagingAdminName, packagingKindUnit } from '../../products/packagingTypes'

const props = defineProps<{
  items: AdminPackagingType[]
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminPackagingType]
  delete: [item: AdminPackagingType]
  refresh: []
}>()

const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return props.items
  return props.items.filter((item) =>
    [item.code, packagingAdminName(item)].some((value) => value.toLowerCase().includes(query))
  )
})

const numberFormat = new Intl.NumberFormat('vi-VN')

function packingLines(item: AdminPackagingType) {
  const unit = packagingKindUnit(item.kind, 'vi')
  return item.options.map((option) => option.cartonsPerContainer
    ? `${option.unitsPerCarton} ${unit}/thùng · ${numberFormat.format(option.cartonsPerContainer)} thùng/cont`
    : `${option.unitsPerCarton} ${unit}/thùng`)
}
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">
        + Thêm dung tích
      </button>
    </AdminPageToolbar>

    <p class="packaging-hint">
      Cấp 4 của bao bì: Loại vỏ &gt; Chất liệu &gt; Kiểu &gt; <strong>Dung tích</strong>, kèm quy cách đóng thùng.
      Sản phẩm chọn ở đây để trang sản phẩm tự hiện quy cách đóng gói và MOQ.
      Loại chưa có số liệu container thì MOQ lấy theo ô admin nhập ở từng sản phẩm.
    </p>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th>Loại bao bì</th>
            <th>Quy cách đóng thùng</th>
            <th>Container</th>
            <th>Sản phẩm dùng</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="item in filteredItems" :key="item.id">
            <td>
              <div class="text-cell">
                <strong>{{ packagingAdminName(item) }}</strong>
                <small>{{ item.code }}</small>
              </div>
            </td>
            <td>
              <span v-for="line in packingLines(item)" :key="line" class="packing-line">{{ line }}</span>
              <span v-if="!item.options.length" class="missing-data">Chưa có số liệu</span>
            </td>
            <td>
              <span v-if="hasContainerSpec(item)">{{ item.containerFeet }}'</span>
              <span v-else class="missing-data">Chưa có</span>
            </td>
            <td>{{ item.productCount }}</td>
            <td class="actions">
              <button type="button" @click="emit('edit', item)">Sửa</button>
              <button type="button" class="danger-text" :disabled="item.productCount > 0"
                :title="item.productCount > 0 ? 'Đang có sản phẩm dùng loại này' : undefined"
                @click="emit('delete', item)">Xóa</button>
            </td>
          </tr>
          <tr v-if="!filteredItems.length">
            <td colspan="5" class="empty-state">Chưa có loại bao bì phù hợp.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} loại bao bì.</p>
    </div>
  </section>
</template>

<style scoped>
.packaging-hint {
  margin: 0 0 14px;
  color: #5f6f65;
  font-size: 13px;
}

.packing-line {
  display: block;
  white-space: nowrap;
}

.missing-data {
  color: #a1aaa4;
  font-size: 11px;
}

.actions button:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
</style>
