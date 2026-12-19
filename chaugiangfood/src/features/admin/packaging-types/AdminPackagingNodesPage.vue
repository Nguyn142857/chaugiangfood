<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminPackagingNode } from '../shared/types'

/** Trang chung cho Chất liệu (level material, mục cha = loại vỏ) và Kiểu (level style, mục cha = chất liệu). */
const props = defineProps<{
  level: 'material' | 'style'
  items: AdminPackagingNode[]
  /** Tên hiển thị của mục cha theo mã */
  parentNames: Record<string, string>
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminPackagingNode]
  delete: [item: AdminPackagingNode]
  refresh: []
}>()

const isMaterial = computed(() => props.level === 'material')
const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return props.items
  return props.items.filter((item) =>
    [item.code, item.name, item.nameEn || '', item.nameZh || '', props.parentNames[item.parentCode] || '']
      .some((value) => value.toLowerCase().includes(query))
  )
})

/** Nhóm theo mục cha để dễ nhìn cây: Lon > nhôm, Chai > PET ... */
const groupedItems = computed(() => {
  const groups = new Map<string, AdminPackagingNode[]>()
  for (const item of filteredItems.value) {
    groups.set(item.parentCode, [...(groups.get(item.parentCode) || []), item])
  }
  return [...groups.entries()]
})

function inUse(item: AdminPackagingNode) {
  return item.childCount > 0 || item.packagingTypeCount > 0
}
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">
        + Thêm {{ isMaterial ? 'chất liệu' : 'kiểu' }}
      </button>
    </AdminPageToolbar>

    <p class="spec-hint">
      <template v-if="isMaterial">
        Cấp 2 của bao bì: Loại vỏ &gt; <strong>Chất liệu</strong> &gt; Kiểu &gt; Dung tích.
        Tên ghép vào tên bao bì, VD "Lon" + "nhôm" → "Lon nhôm 330ml".
      </template>
      <template v-else>
        Cấp 3 của bao bì: Loại vỏ &gt; Chất liệu &gt; <strong>Kiểu</strong> &gt; Dung tích.
        Kiểu không bắt buộc; hiện trong ngoặc sau tên bao bì, VD "Lon nhôm 330ml (Sleek)".
      </template>
    </p>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th>{{ isMaterial ? 'Loại vỏ' : 'Chất liệu' }}</th>
            <th>Tên (VI)</th>
            <th>Tên EN / ZH</th>
            <th v-if="isMaterial">Kiểu</th>
            <th>Loại bao bì dùng</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <template v-for="[parentCode, children] in groupedItems" :key="parentCode">
            <tr v-for="(item, index) in children" :key="item.id">
              <td>
                <strong v-if="index === 0">{{ parentNames[parentCode] || parentCode }}</strong>
              </td>
              <td>
                <div class="text-cell">
                  <strong>{{ item.name }}</strong>
                  <small>{{ item.code }}</small>
                </div>
              </td>
              <td>{{ item.nameEn || '—' }} / {{ item.nameZh || '—' }}</td>
              <td v-if="isMaterial">{{ item.childCount }}</td>
              <td>{{ item.packagingTypeCount }}</td>
              <td class="actions">
                <button type="button" @click="emit('edit', item)">Sửa</button>
                <button type="button" class="danger-text" :disabled="inUse(item)"
                  :title="inUse(item) ? 'Đang được dùng' : undefined" @click="emit('delete', item)">Xóa</button>
              </td>
            </tr>
          </template>
          <tr v-if="!filteredItems.length">
            <td :colspan="isMaterial ? 6 : 5" class="empty-state">Chưa có mục phù hợp.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} {{ isMaterial ? 'chất liệu' : 'kiểu' }}.</p>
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
