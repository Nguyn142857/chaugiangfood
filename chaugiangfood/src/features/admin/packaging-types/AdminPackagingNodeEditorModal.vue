<script setup lang="ts">
import { computed } from 'vue'
import type { PackagingNodeEditorForm } from '../shared/form-types'

/** Form chung cho Chất liệu (mục cha = loại vỏ) và Kiểu (mục cha = chất liệu). */
const props = defineProps<{
  level: 'material' | 'style'
  parentOptions: { code: string, label: string }[]
}>()

const form = defineModel<PackagingNodeEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()

const isMaterial = computed(() => props.level === 'material')
const title = computed(() => isMaterial.value ? 'chất liệu' : 'kiểu')

function normalizeCode() {
  form.value.code = form.value.code.normalize('NFD').replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd').replace(/Đ/g, 'D')
    .toLowerCase().replace(/[^a-z0-9_]+/g, '_').replace(/^_+|_+$/g, '')
}
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true" :aria-label="title">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">{{ isMaterial ? 'CHẤT LIỆU' : 'KIỂU BAO BÌ' }}</p>
          <h2>{{ form.id ? `Cập nhật ${title}` : `Thêm ${title}` }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>
          {{ isMaterial ? 'Thuộc loại vỏ' : 'Thuộc chất liệu' }}
          <select v-model="form.parentCode" required :disabled="form.id > 0">
            <option value="" disabled>Chọn {{ isMaterial ? 'loại vỏ' : 'chất liệu' }}</option>
            <option v-for="option in parentOptions" :key="option.code" :value="option.code">{{ option.label }}</option>
          </select>
          <small v-if="form.id">Không đổi được sau khi tạo.</small>
        </label>
        <label>
          Mã
          <input v-model="form.code" required maxlength="20" pattern="[a-z0-9_]{2,20}" :disabled="form.id > 0"
            :placeholder="isMaterial ? 'VD: glass' : 'VD: slim'" @blur="normalizeCode">
          <small>{{ form.id ? 'Mã không đổi được vì loại bao bì lưu theo mã.' : 'Chữ thường, số và dấu gạch dưới.' }}</small>
        </label>
        <label>
          Tên (tiếng Việt)
          <input v-model="form.name" required maxlength="100" :placeholder="isMaterial ? 'VD: thủy tinh' : 'VD: Slim'">
          <small v-if="isMaterial">Viết thường nếu đứng sau tên vỏ, VD "Chai" + "thủy tinh" → "Chai thủy tinh 330ml".</small>
        </label>
        <label>Tên tiếng Anh<input v-model="form.nameEn" maxlength="100" :placeholder="isMaterial ? 'VD: glass' : 'VD: Slim'"></label>
        <label>Tên tiếng Trung<input v-model="form.nameZh" maxlength="100" :placeholder="isMaterial ? 'VD: 玻璃' : 'VD: 细高罐'"></label>
        <label>Thứ tự hiển thị<input v-model="form.sortOrder" type="number" step="1"></label>

        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button">Lưu {{ title }}</button>
        </div>
      </form>
    </section>
  </div>
</template>
