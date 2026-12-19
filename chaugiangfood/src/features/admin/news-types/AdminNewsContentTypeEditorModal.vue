<script setup lang="ts">
import type { NewsContentTypeEditorForm } from '../shared/form-types'

const form = defineModel<NewsContentTypeEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()

function normalizeCode() {
  form.value.code = form.value.code.toUpperCase().replace(/[^A-Z0-9_]+/g, '_').replace(/^_+|_+$/g, '')
}

/** Đường dẫn: chữ thường không dấu, nối bằng gạch ngang; bỏ trống thì lấy theo mã. */
function normalizeUrlSlug() {
  const source = form.value.urlSlug.trim() || form.value.code
  form.value.urlSlug = source.normalize('NFD').replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd').replace(/Đ/g, 'D')
    .toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '')
}
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true" aria-label="Loại nội dung">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">LOẠI NỘI DUNG</p>
          <h2>{{ form.id ? 'Cập nhật loại nội dung' : 'Thêm loại nội dung' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>
          Mã
          <input v-model="form.code" required maxlength="20" pattern="[A-Z0-9_]{2,20}" :disabled="form.id > 0"
            placeholder="VD: PRESS" @blur="normalizeCode">
          <small>{{ form.id ? 'Mã không đổi được vì bài viết lưu theo mã.' : 'Chữ in hoa, số và dấu gạch dưới.' }}</small>
        </label>
        <label>
          Đường dẫn
          <input v-model="form.urlSlug" required maxlength="50" pattern="[a-z0-9]+(-[a-z0-9]+)*"
            placeholder="VD: press" @blur="normalizeUrlSlug">
          <small>
            Trang chi tiết: /home/blog/{{ form.urlSlug || '…' }}/&lt;slug bài&gt;.
            <template v-if="form.id">Đổi đường dẫn thì link cũ vẫn mở được bài, nhưng Google cần thời gian cập nhật.</template>
          </small>
        </label>
        <label>Tên (tiếng Việt)<input v-model="form.name" required maxlength="100" placeholder="VD: Thông cáo báo chí"></label>
        <label>Tên tiếng Anh<input v-model="form.nameEn" maxlength="100"></label>
        <label>Tên tiếng Trung<input v-model="form.nameZh" maxlength="100"></label>
        <label>Thứ tự hiển thị<input v-model="form.sortOrder" type="number" step="1"></label>

        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button">Lưu loại nội dung</button>
        </div>
      </form>
    </section>
  </div>
</template>
