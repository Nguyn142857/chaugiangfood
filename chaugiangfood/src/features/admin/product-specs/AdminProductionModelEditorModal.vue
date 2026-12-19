<script setup lang="ts">
import type { ProductionModelEditorForm } from '../shared/form-types'

const form = defineModel<ProductionModelEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()

function normalizeCode() {
  form.value.code = form.value.code.toUpperCase().replace(/[^A-Z0-9_]+/g, '_').replace(/^_+|_+$/g, '')
}
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true" aria-label="Nguyên liệu">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">NGUYÊN LIỆU</p>
          <h2>{{ form.id ? 'Cập nhật nguyên liệu' : 'Thêm nguyên liệu' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>
          Mã
          <input v-model="form.code" required maxlength="20" pattern="[A-Z0-9_]{2,20}" :disabled="form.id > 0"
            placeholder="VD: OEM_ODM" @blur="normalizeCode">
          <small>{{ form.id ? 'Mã không đổi được vì sản phẩm lưu theo mã.' : 'Chữ in hoa, số và dấu gạch dưới.' }}</small>
        </label>
        <label>Thứ tự hiển thị<input v-model="form.sortOrder" type="number" step="1"></label>
        <label>Tên (tiếng Việt)<input v-model="form.name" required maxlength="100" placeholder="VD: OEM / ODM"></label>
        <label>Tên tiếng Anh<input v-model="form.nameEn" maxlength="100"></label>
        <label>Tên tiếng Trung<input v-model="form.nameZh" maxlength="100"></label>

        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button">Lưu nguyên liệu</button>
        </div>
      </form>
    </section>
  </div>
</template>
