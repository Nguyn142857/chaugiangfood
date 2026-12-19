<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import AdminPageToolbar from '../shared/AdminPageToolbar.vue'
import type { AdminNewsContentType } from '../shared/types'

const props = defineProps<{
  items: AdminNewsContentType[]
  loading: boolean
}>()

const emit = defineEmits<{
  add: []
  edit: [item: AdminNewsContentType]
  delete: [item: AdminNewsContentType]
  refresh: []
}>()

const searchQuery = ref('')
watch(() => props.items, () => { searchQuery.value = '' })

const filteredItems = computed(() => {
  const query = searchQuery.value.trim().toLowerCase()
  if (!query) return props.items
  return props.items.filter((item) =>
    [item.code, item.urlSlug, item.name, item.nameEn || '', item.nameZh || '']
      .some((value) => value.toLowerCase().includes(query))
  )
})
</script>

<template>
  <section class="section-content admin-list-page">
    <AdminPageToolbar v-model:search-query="searchQuery" refreshable @refresh="emit('refresh')">
      <button class="primary-button" type="button" @click="emit('add')">+ Thêm loại nội dung</button>
    </AdminPageToolbar>

    <p class="spec-hint">
      Danh sách cho ô "Loại nội dung" ở form bài viết. Trang chi tiết bài có đường dẫn
      <code>/home/blog/&lt;đường dẫn&gt;/&lt;slug bài&gt;</code>; tên hiện theo ngôn ngữ đang xem.
    </p>

    <div v-if="loading" class="loading-state">Đang tải dữ liệu...</div>
    <div v-else class="table-panel">
      <table>
        <thead>
          <tr>
            <th>Tên (VI)</th>
            <th>Đường dẫn</th>
            <th>Tên tiếng Anh</th>
            <th>Tên tiếng Trung</th>
            <th>Bài viết</th>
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
            <td><code class="path-code">/home/blog/{{ item.urlSlug }}/…</code></td>
            <td>{{ item.nameEn || '—' }}</td>
            <td>{{ item.nameZh || '—' }}</td>
            <td>{{ item.articleCount }}</td>
            <td class="actions">
              <button type="button" @click="emit('edit', item)">Sửa</button>
              <button type="button" class="danger-text" :disabled="item.articleCount > 0"
                :title="item.articleCount > 0 ? 'Đang có bài viết dùng loại này' : undefined"
                @click="emit('delete', item)">Xóa</button>
            </td>
          </tr>
          <tr v-if="!filteredItems.length">
            <td colspan="6" class="empty-state">Chưa có loại nội dung phù hợp.</td>
          </tr>
        </tbody>
      </table>
      <p class="table-footnote">Đang hiển thị {{ filteredItems.length }} loại nội dung.</p>
    </div>
  </section>
</template>

<style scoped>
.spec-hint {
  margin: 0 0 14px;
  color: #5f6f65;
  font-size: 13px;
}

.spec-hint code,
.path-code {
  padding: 2px 6px;
  border-radius: 6px;
  background: #eef4ef;
  color: #1f5134;
  font-size: 12px;
}

.actions button:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}
</style>
