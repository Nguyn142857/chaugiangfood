<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { PackagingTypeEditorForm } from '../shared/form-types'
import {
  packagingAdminName, packagingKinds, packagingKindUnit, packagingMaterials, packagingStyles
} from '../../products/packagingTypes'

const form = defineModel<PackagingTypeEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()

const unit = computed(() => form.value.kind ? packagingKindUnit(form.value.kind, 'vi') : 'đơn vị')
const previewName = computed(() => packagingAdminName({
  kind: form.value.kind,
  material: form.value.material,
  sizeMl: Number(form.value.sizeMl) || 0,
  style: form.value.style || null
}))

// Chọn theo cấp: Loại vỏ > Chất liệu > Kiểu; đổi cấp trên thì bỏ lựa chọn cấp dưới không còn hợp lệ
const materialOptions = computed(() => packagingMaterials.value.filter((item) => item.parentCode === form.value.kind))
const styleOptions = computed(() => packagingStyles.value.filter((item) => item.parentCode === form.value.material))
watch(() => form.value.kind, () => {
  if (!materialOptions.value.some((item) => item.code === form.value.material)) {
    form.value.material = materialOptions.value.length === 1 ? materialOptions.value[0].code : ''
  }
})
watch(() => form.value.material, () => {
  if (form.value.style && !styleOptions.value.some((item) => item.code === form.value.style)) form.value.style = ''
})

/** Mã gợi ý khi tạo mới, VD CAN_330_SLEEK / PET_500_SQUARE; người dùng sửa tay thì thôi gợi ý. */
const codeEdited = ref(false)
const suggestedCode = computed(() => {
  if (!form.value.material || !form.value.sizeMl) return ''
  const prefix = form.value.kind === 'can' ? 'CAN' : form.value.material.toUpperCase()
  return [prefix, form.value.sizeMl, form.value.style.toUpperCase()].filter(Boolean).join('_')
})
watch(suggestedCode, (code) => {
  if (!form.value.id && !codeEdited.value && code) form.value.code = code
})
/** Đã nhập số thùng / container ở dòng nào thì bắt buộc chọn loại container. */
const containerRequired = computed(() => form.value.options.some((option) => option.cartonsPerContainer.trim()))

function addOption() {
  form.value.options.push({ unitsPerCarton: '', cartonsPerContainer: '' })
}

function removeOption(index: number) {
  form.value.options.splice(index, 1)
}

function normalizeCode() {
  form.value.code = form.value.code.toUpperCase().replace(/[^A-Z0-9_]+/g, '_').replace(/^_+|_+$/g, '')
}
</script>

<template>
  <div class="modal-backdrop" role="presentation" @click.self="emit('close')">
    <section class="editor-modal" role="dialog" aria-modal="true" aria-label="Loại bao bì">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">LOẠI BAO BÌ</p>
          <h2>{{ form.id ? 'Cập nhật loại bao bì' : 'Thêm loại bao bì' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>

      <form class="form-grid" @submit.prevent="emit('save')">
        <label>
          Mã
          <input v-model="form.code" required maxlength="30" pattern="[A-Z0-9_]{2,30}" :disabled="form.id > 0"
            placeholder="VD: CAN_330_SLEEK" @input="codeEdited = true" @blur="normalizeCode">
          <small>{{ form.id ? 'Mã không đổi được vì sản phẩm lưu theo mã.' : 'Tự gợi ý theo lựa chọn bên dưới; sửa được.' }}</small>
        </label>
        <label>
          Loại vỏ
          <select v-model="form.kind" required>
            <option value="" disabled>Chọn loại vỏ</option>
            <option v-for="kind in packagingKinds" :key="kind.id" :value="kind.code">{{ kind.name }}</option>
          </select>
          <small>Thêm / sửa ở mục "Loại vỏ".</small>
        </label>
        <label>
          Chất liệu
          <select v-model="form.material" required :disabled="!form.kind">
            <option value="" disabled>{{ form.kind ? 'Chọn chất liệu' : 'Chọn loại vỏ trước' }}</option>
            <option v-for="material in materialOptions" :key="material.id" :value="material.code">{{ material.name }}</option>
          </select>
          <small>Thêm / sửa ở mục "Chất liệu".</small>
        </label>
        <label>
          Kiểu
          <select v-model="form.style" :disabled="!form.material">
            <option value="">Không có kiểu</option>
            <option v-for="style in styleOptions" :key="style.id" :value="style.code">{{ style.name }}</option>
          </select>
          <small>Thêm / sửa ở mục "Kiểu bao bì".</small>
        </label>
        <label>Dung tích (ml)<input v-model="form.sizeMl" type="number" min="1" max="10000" required></label>
        <label>
          Loại container
          <select v-model="form.containerFeet" :required="containerRequired">
            <option value="">Chưa có số liệu</option>
            <option value="20">20'</option>
            <option value="40">40'</option>
          </select>
          <small>Có loại container thì trang sản phẩm tự hiện MOQ "1 x {{ form.containerFeet || '20' }}' FCL / SKU".</small>
        </label>
        <label>Thứ tự hiển thị<input v-model="form.sortOrder" type="number" step="1"></label>

        <fieldset class="full-field option-fieldset">
          <legend>Cách đóng thùng</legend>
          <div v-for="(option, index) in form.options" :key="index" class="option-row">
            <label>
              Số {{ unit }} / thùng
              <input v-model="option.unitsPerCarton" type="number" min="1" max="1000" required>
            </label>
            <label>
              Số thùng / container
              <input v-model="option.cartonsPerContainer" type="number" min="1" max="100000"
                placeholder="Để trống nếu chưa có">
            </label>
            <button type="button" class="danger-text" @click="removeOption(index)">Xóa dòng</button>
          </div>
          <button type="button" class="secondary-button" :disabled="form.options.length >= 10" @click="addOption">
            + Thêm cách đóng thùng
          </button>
        </fieldset>

        <p class="full-field preview-name">Hiển thị: <strong>{{ previewName }}</strong></p>

        <div class="modal-actions full-field">
          <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
          <button type="submit" class="primary-button">Lưu loại bao bì</button>
        </div>
      </form>
    </section>
  </div>
</template>

<style scoped>
.option-fieldset {
  display: grid;
  gap: 10px;
  margin: 0;
  padding: 12px 14px;
  border: 1px solid #dfe8e2;
  border-radius: 10px;
}

.option-fieldset legend {
  padding: 0 6px;
  color: #43574b;
  font-size: 12px;
  font-weight: 700;
}

.option-row {
  display: grid;
  grid-template-columns: 1fr 1fr auto;
  gap: 10px;
  align-items: end;
}

.option-row .danger-text {
  min-height: 40px;
  border: 0;
  background: transparent;
  color: #ac5148;
  font: inherit;
  font-size: 11px;
  font-weight: 700;
  cursor: pointer;
}

.option-fieldset > .secondary-button {
  justify-self: start;
}

.preview-name {
  margin: 0;
  color: #5f6f65;
  font-size: 12px;
}

@media (max-width: 600px) {
  .option-row {
    grid-template-columns: 1fr;
  }
}
</style>
