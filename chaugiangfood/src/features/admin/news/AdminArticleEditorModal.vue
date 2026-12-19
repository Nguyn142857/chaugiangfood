<script setup lang="ts">
import AdminRichTextField from '../shared/AdminRichTextField.vue'
import type { ArticleEditorForm } from '../shared/form-types'
import type { AdminCategory } from '../shared/types'
import { useAutoSlug } from '../shared/useAutoSlug'
import { newsContentTypes } from '../../news/newsContentTypes'

const props = defineProps<{
  categoryOptions: AdminCategory[]
  uploadCroppedImage: (file: File) => Promise<string>
  /** Hiện như một trang riêng (/admin/news/{slug}) thay vì hộp thoại */
  asPage?: boolean
}>()

const form = defineModel<ArticleEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
  'upload-image': [file: File]
}>()

// Slug tự sinh theo tiêu đề
const { normalizeSlug } = useAutoSlug({
  source: () => form.value.title,
  getSlug: () => form.value.slug,
  setSlug: (slug) => { form.value.slug = slug },
  isNew: () => !form.value.id
})

function onImageSelected(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (file) emit('upload-image', file)
}
</script>

<template>
  <div :class="props.asPage ? 'article-editor-page' : 'modal-backdrop'"
    @click.self="!props.asPage && emit('close')">
    <form class="editor-modal article-editor-modal" :class="{ 'is-page': props.asPage }" @submit.prevent="emit('save')">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">QUẢN LÝ NỘI DUNG</p>
          <h2>{{ form.id ? 'Chỉnh sửa bài viết' : 'Tạo bài viết' }}</h2>
        </div>
        <button v-if="props.asPage" type="button" class="secondary-button" @click="emit('close')">← Danh sách bài viết</button>
        <button v-else type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>
      <div class="form-grid">
        <label>Tiêu đề<input v-model="form.title" required maxlength="255"></label>
        <label>Tiêu đề tiếng Anh<input v-model="form.titleEn"></label>
        <label>Tiêu đề tiếng Trung<input v-model="form.titleZh" maxlength="255"></label>
        <label>
          Slug
          <input v-model="form.slug" required maxlength="255" placeholder="tieu-de-bai-viet" @blur="normalizeSlug">
          <small>Tự sinh theo tiêu đề.</small>
        </label>
        <label>
          Loại nội dung
          <select v-model="form.eventType" required>
            <option v-if="form.eventType && !newsContentTypes.some((type) => type.code === form.eventType)"
              :value="form.eventType">{{ form.eventType }}</option>
            <option v-for="type in newsContentTypes" :key="type.id" :value="type.code">{{ type.name }}</option>
          </select>
          <small>Thêm / sửa ở mục "Loại nội dung".</small>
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
        <AdminRichTextField v-model="form.summaryZh" label="Tóm tắt tiếng Trung" height="summary"
          :upload-cropped-image="uploadCroppedImage" />
        <AdminRichTextField v-model="form.contentEn" label="Nội dung bài viết tiếng Anh" height="content"
          :upload-cropped-image="uploadCroppedImage" />
        <AdminRichTextField v-model="form.contentZh" label="Nội dung bài viết tiếng Trung" height="content"
          :upload-cropped-image="uploadCroppedImage" />
        <label class="full-field">
          Ảnh bài viết
          <input type="file" accept="image/jpeg,image/png,image/webp,image/gif" @change="onImageSelected">
          <small v-if="form.imageUrl">Đã có ảnh: {{ form.imageUrl }}</small>
        </label>
        <label>Video (URL)<input v-model="form.videoUrl" type="url"></label>
        <label>Tiêu đề SEO<input v-model="form.seoTitle" maxlength="255"></label>
        <label>Tiêu đề SEO tiếng Anh<input v-model="form.seoTitleEn" maxlength="255"></label>
        <label>Tiêu đề SEO tiếng Trung<input v-model="form.seoTitleZh" maxlength="255"></label>
        <label class="full-field">Mô tả SEO<textarea v-model="form.seoDescription" maxlength="500" rows="2"></textarea></label>
        <label class="full-field">Mô tả SEO tiếng Anh<textarea v-model="form.seoDescriptionEn" maxlength="500" rows="2"></textarea></label>
        <label class="full-field">Mô tả SEO tiếng Trung<textarea v-model="form.seoDescriptionZh" maxlength="500" rows="2"></textarea></label>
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
