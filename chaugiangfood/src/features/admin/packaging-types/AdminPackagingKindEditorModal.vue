<script setup lang="ts">
import type { PackagingKindEditorForm } from '../shared/form-types'

const form = defineModel<PackagingKindEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()

function normalizeCode() {
  form.value.code = form.value.code.normalize('NFD').replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd').replace(/Đ/g, 'D')
    .toLowerCase().replace(/[^a-z0-9_]+/g, '_').replace(/^_+|_+$/g, '')
}
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true" aria-label="Loại vỏ">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">LOẠI VỎ</p>
          <h2>{{ form.id ? 'Cập nhật loại vỏ' : 'Thêm loại vỏ' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>
          Mã
          <input v-model="form.code" required maxlength="20" pattern="[a-z0-9_]{2,20}" :disabled="form.id > 0"
            placeholder="VD: box" @blur="normalizeCode">
          <small>{{ form.id ? 'Mã không đổi được vì loại bao bì lưu theo mã.' : 'Chữ thường, số và dấu gạch dưới.' }}</small>
        </label>
        <label>Thứ tự hiển thị<input v-model="form.sortOrder" type="number" step="1"></label>
        <label>
          Tên (tiếng Việt)
          <input v-model="form.name" required maxlength="100" placeholder="VD: Hộp">
          <small>Hiện thành "{{ form.name || 'Tên' }} &lt;chất liệu&gt; 330ml".</small>
        </label>
        <label>
          Đơn vị (tiếng Việt)
          <input v-model="form.unit" required maxlength="30" placeholder="VD: hộp">
          <small>Hiện thành "24 {{ form.unit || 'đơn vị' }}/thùng".</small>
        </label>
        <label>
          Tên tiếng Anh
          <input v-model="form.nameEn" maxlength="100" placeholder="VD: box">
          <small>Hiện thành "330ml &lt;material&gt; {{ form.nameEn || 'name' }}".</small>
        </label>
        <label>Đơn vị tiếng Anh<input v-model="form.unitEn" maxlength="30" placeholder="VD: boxes"></label>
        <label>
          Tên tiếng Trung
          <input v-model="form.nameZh" maxlength="100" placeholder="VD: 盒">
          <small>Hiện thành "330ml &lt;材料&gt;{{ form.nameZh || '名称' }}".</small>
        </label>
        <label>Đơn vị tiếng Trung<input v-model="form.unitZh" maxlength="30" placeholder="VD: 盒"></label>

        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button">Lưu loại vỏ</button>
        </div>
      </form>
    </section>
  </div>
</template>
