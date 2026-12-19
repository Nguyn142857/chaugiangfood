<script setup lang="ts">
import type { CertificationEditorForm } from '../shared/form-types'

defineProps<{
  imageUploading?: boolean
}>()

const form = defineModel<CertificationEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
  'upload-image': [file: File]
}>()

function onImageSelected(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (file) emit('upload-image', file)
  input.value = ''
}

function removeImage() {
  form.value.certificateUrl = ''
}
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true" aria-label="Chứng nhận">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">THƯ VIỆN CHỨNG NHẬN</p>
          <h2>{{ form.id ? 'Cập nhật chứng nhận' : 'Thêm chứng nhận' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>Tên chứng nhận<input v-model="form.certName" required maxlength="150"
            placeholder="Tên gọn, VD: ISO 22000"></label>
        <label>
          Mã chứng nhận
          <input v-model="form.certCode" maxlength="50" placeholder="Để trống để tự sinh, VD: ISO22000">
        </label>
        <label>Đơn vị cấp<input v-model="form.issuedBy" maxlength="255"></label>
        <label>Số chứng nhận<input v-model="form.certificateNumber" maxlength="100"></label>
        <label>Ngày cấp<input v-model="form.issuedDate" type="date"></label>
        <label>Hiệu lực đến<input v-model="form.validUntil" type="date" :min="form.issuedDate || undefined"></label>
        <label class="full-field">
          Ảnh chứng nhận
          <input type="file" accept="image/jpeg,image/png,image/webp,image/gif" :disabled="imageUploading"
            @change="onImageSelected">
          <div v-if="form.certificateUrl" class="category-image-preview">
            <img :src="form.certificateUrl" :alt="form.certName || 'Ảnh chứng nhận'">
            <button type="button" class="danger-text" :disabled="imageUploading" @click="removeImage">Xóa ảnh</button>
          </div>
          <small v-else>Chỉ tải lên một lần; mọi sản phẩm chọn chứng nhận này đều dùng chung ảnh.</small>
        </label>
        <label class="full-field">Ghi chú<textarea v-model="form.notes" rows="2" maxlength="500"></textarea></label>

        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button" :disabled="imageUploading">Lưu chứng nhận</button>
        </div>
      </form>
    </section>
  </div>
</template>
