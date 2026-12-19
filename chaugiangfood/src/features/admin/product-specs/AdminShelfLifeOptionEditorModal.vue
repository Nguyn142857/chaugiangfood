<script setup lang="ts">
import type { ShelfLifeOptionEditorForm } from '../shared/form-types'

const form = defineModel<ShelfLifeOptionEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true" aria-label="Hạn sử dụng">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">HẠN SỬ DỤNG</p>
          <h2>{{ form.id ? 'Cập nhật mốc hạn sử dụng' : 'Thêm mốc hạn sử dụng' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>
          Số tháng
          <input v-model="form.months" type="number" min="1" max="120" step="1" required>
          <small v-if="form.id">Sản phẩm đang dùng mốc này sẽ đổi theo số tháng mới.</small>
        </label>

        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button">Lưu</button>
        </div>
      </form>
    </section>
  </div>
</template>
