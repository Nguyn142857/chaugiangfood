<script setup lang="ts">
import type { CategoryEditorForm } from '../form-types'

defineProps<{
  form: CategoryEditorForm
  kind: 'product' | 'news'
}>()

const emit = defineEmits<{
  close: []
  save: []
  'update:form': [form: CategoryEditorForm]
}>()
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true"
      :aria-label="kind === 'product' ? 'Danh mục sản phẩm' : 'Danh mục bài viết'">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">{{ kind === 'product' ? 'DANH MỤC SẢN PHẨM' : 'DANH MỤC BÀI VIẾT' }}</p>
          <h2>{{ form.id ? 'Cập nhật danh mục' : 'Thêm danh mục' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>Tên tiếng Việt<input v-model="form.name" required maxlength="255"></label>
        <label>Tên tiếng Anh<input v-model="form.nameEn" maxlength="255"></label>
        <label>Slug<input v-model="form.slug" required maxlength="255" placeholder="ten-danh-muc"></label>
        <label>Thứ tự<input v-model="form.sortOrder" type="number" min="0" required></label>
        <label class="full-field">Mô tả<textarea v-model="form.description" rows="3"></textarea></label>
        <label class="full-field">Mô tả tiếng Anh<textarea v-model="form.descriptionEn" rows="3"></textarea></label>
        <label v-if="kind === 'product'" class="full-field">Ảnh danh mục<input v-model="form.imageUrl" maxlength="500"></label>
        <label class="check-field full-field">
          <input v-model="form.active" type="checkbox">
          Đang hoạt động
        </label>
        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button">Lưu danh mục</button>
        </div>
      </form>
    </section>
  </div>
</template>
