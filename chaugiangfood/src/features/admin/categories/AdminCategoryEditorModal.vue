<script setup lang="ts">
import type { CategoryEditorForm } from '../shared/form-types'
import { useAutoSlug } from '../shared/useAutoSlug'

const { form, kind, imageUploading } = defineProps<{
  form: CategoryEditorForm
  kind: 'product' | 'news'
  imageUploading?: boolean
}>()

const emit = defineEmits<{
  close: []
  save: []
  'upload-image': [file: File]
  'update:form': [form: CategoryEditorForm]
}>()

// Slug tự sinh theo tên tiếng Việt
const { normalizeSlug } = useAutoSlug({
  source: () => form.name,
  getSlug: () => form.slug,
  setSlug: (slug) => { form.slug = slug },
  isNew: () => !form.id
})

function onImageSelected(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (file) emit('upload-image', file)
  input.value = ''
}

function removeImage() {
  form.imageUrl = ''
}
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
        <label>Tên tiếng Trung<input v-model="form.nameZh" maxlength="255"></label>
        <label>
          Slug
          <input v-model="form.slug" required maxlength="255" placeholder="ten-danh-muc" @blur="normalizeSlug">
          <small>Tự sinh theo tên tiếng Việt.</small>
        </label>
        <label>Thứ tự<input v-model="form.sortOrder" type="number" min="0" required></label>
        <label class="full-field">Mô tả<textarea v-model="form.description" rows="3"></textarea></label>
        <label class="full-field">Mô tả tiếng Anh<textarea v-model="form.descriptionEn" rows="3"></textarea></label>
        <label class="full-field">Mô tả tiếng Trung<textarea v-model="form.descriptionZh" rows="3"></textarea></label>
        <label v-if="kind === 'product'" class="full-field">
          Ảnh danh mục
          <input type="file" accept="image/jpeg,image/png,image/webp,image/gif"
            :disabled="imageUploading" @change="onImageSelected">
          <div v-if="form.imageUrl" class="category-image-preview">
            <img :src="form.imageUrl" :alt="form.name || 'Ảnh danh mục'">
            <button type="button" class="danger-text" :disabled="imageUploading" @click="removeImage">
              Xóa ảnh
            </button>
          </div>
          <small v-else>Chưa có ảnh. Chỉ có thể gán một ảnh cho danh mục.</small>
          <small v-if="imageUploading">Đang tải ảnh lên...</small>
        </label>
        <label class="check-field full-field">
          <input v-model="form.active" type="checkbox">
          Đang hoạt động
        </label>
        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button" :disabled="imageUploading">Lưu danh mục</button>
        </div>
      </form>
    </section>
  </div>
</template>
