<script setup lang="ts">
import AdminRichTextField from '../shared/AdminRichTextField.vue'
import type { ArticleEditorForm } from '../shared/form-types'
import type { AdminCategory } from '../shared/types'

defineProps<{
  categoryOptions: AdminCategory[]
  uploadCroppedImage: (file: File) => Promise<string>
}>()

const form = defineModel<ArticleEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
  'upload-image': [file: File]
}>()

function onImageSelected(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (file) emit('upload-image', file)
}
</script>

<template>
  <div class="modal-backdrop" @click.self="emit('close')">
    <form class="editor-modal article-editor-modal" @submit.prevent="emit('save')">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">QUẢN LÝ NỘI DUNG</p>
          <h2>{{ form.id ? 'Chỉnh sửa bài viết' : 'Tạo bài viết' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>
      <div class="form-grid">
        <label>Tiêu đề<input v-model="form.title" required maxlength="255"></label>
        <label>Tiêu đề tiếng Anh<input v-model="form.titleEn"></label>
        <label>Slug<input v-model="form.slug" required maxlength="255"></label>
        <label>
          Loại nội dung
          <select v-model="form.eventType">
            <option value="NEWS">Tin tức</option>
            <option value="EVENT">Sự kiện</option>
          </select>
        </label>
        <label>
          Danh mục bài viết
          <select v-model="form.newsCategoryId">
            <option value="">Không phân loại</option>
            <option v-for="category in categoryOptions" :key="category.id" :value="String(category.id)">
              {{ category.name }}
            </option>
          </select>
        </label>
        <AdminRichTextField v-model="form.summary" label="Tóm tắt" height="summary"
          :upload-cropped-image="uploadCroppedImage" />
        <AdminRichTextField v-model="form.content" label="Nội dung bài viết" height="content" required
          :upload-cropped-image="uploadCroppedImage" />
        <AdminRichTextField v-model="form.summaryEn" label="Tóm tắt tiếng Anh" height="summary"
          :upload-cropped-image="uploadCroppedImage" />
        <AdminRichTextField v-model="form.contentEn" label="Nội dung bài viết tiếng Anh" height="content"
          :upload-cropped-image="uploadCroppedImage" />
        <label class="full-field">
          Ảnh bài viết
          <input type="file" accept="image/jpeg,image/png,image/webp,image/gif" @change="onImageSelected">
          <small v-if="form.imageUrl">Đã có ảnh: {{ form.imageUrl }}</small>
        </label>
        <label>Video (URL)<input v-model="form.videoUrl" type="url"></label>
        <label>
          Trạng thái
          <select v-model="form.status">
            <option value="DRAFT">Bản nháp</option>
            <option value="PUBLISHED">Đăng bài</option>
            <option value="ARCHIVED">Lưu trữ</option>
          </select>
        </label>
        <label class="check-field"><input v-model="form.featured" type="checkbox"> Bài viết nổi bật</label>
      </div>
      <div class="modal-actions">
        <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
        <button class="primary-button" type="submit">Lưu bài viết</button>
      </div>
    </form>
  </div>
</template>
