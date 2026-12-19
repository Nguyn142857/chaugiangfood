<script setup lang="ts">
import type { ProductEditorForm } from '../shared/form-types'
import type {
  AdminCertification, AdminProductionModel, AdminShelfLifeOption, ProductCategoryOption
} from '../shared/types'
import { useProductEditorForm } from './useProductEditorForm'
import { computed, ref, watch } from 'vue'
import {
  findPackagingType, hasContainerSpec, packagingAdminLabel, packagingKinds, packagingMaterials, packagingStyles,
  packagingTypes
} from '../../products/packagingTypes'

const props = defineProps<{
  categoryOptions: ProductCategoryOption[]
  certificationOptions: AdminCertification[]
  productionModelOptions: AdminProductionModel[]
  shelfLifeOptions: AdminShelfLifeOption[]
}>()
const form = defineModel<ProductEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
  'upload-image': [file: File]
  'upload-additional-images': [files: File[]]
  'upload-safety-certificate-images': [files: File[]]
}>()

const {
  normalizeSlug,
  removeAdditionalImage,
  removeThumbnailImage,
  addCategory,
  setCategoryNames,
  setPrimaryCategory,
  removeCategory
} = useProductEditorForm(form, () => props.categoryOptions)

// Việc tải ảnh lên do trang cha xử lý; component chỉ chuyển file đã chọn lên trên
function onImageSelected(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (file) emit('upload-image', file)
  input.value = ''
}

function onAdditionalImagesSelected(event: Event) {
  const input = event.target as HTMLInputElement
  const files = Array.from(input.files || [])
  if (files.length) emit('upload-additional-images', files)
}

/** Tick / bỏ tick một chứng nhận trong thư viện; giữ thứ tự theo lúc chọn. */
function toggleCertification(id: number, checked: boolean) {
  const ids = form.value.certificationIds
  if (checked && !ids.includes(id)) ids.push(id)
  if (!checked) form.value.certificationIds = ids.filter((item) => item !== id)
}

/**
 * Chọn bao bì theo 4 cấp: Loại vỏ > Chất liệu > Kiểu > Dung tích; cấp cuối là loại bao bì (mã lưu vào sản phẩm).
 * NO_STYLE: loại bao bì không có kiểu.
 */
const NO_STYLE = '__none'
const pickedKind = ref('')
const pickedMaterial = ref('')
const pickedStyle = ref('')

/** Đồng bộ các ô chọn theo loại bao bì đang lưu (mở form sửa, hoặc đổi sản phẩm). */
watch([() => form.value.packagingType, packagingTypes], () => {
  const type = findPackagingType(form.value.packagingType)
  if (!type) return
  pickedKind.value = type.kind
  pickedMaterial.value = type.material
  pickedStyle.value = type.style || NO_STYLE
}, { immediate: true })

const materialOptions = computed(() => packagingMaterials.value.filter((item) => item.parentCode === pickedKind.value))
const typesOfMaterial = computed(() => packagingTypes.value.filter((type) => type.material === pickedMaterial.value))
/** Chỉ hiện kiểu đang có loại bao bì; "Không có kiểu" khi có loại bao bì không ghi kiểu. */
const styleOptions = computed(() => {
  const used = new Set(typesOfMaterial.value.map((type) => type.style || NO_STYLE))
  const options = packagingStyles.value
    .filter((style) => style.parentCode === pickedMaterial.value && used.has(style.code))
    .map((style) => ({ value: style.code, label: style.name }))
  return used.has(NO_STYLE) ? [{ value: NO_STYLE, label: 'Không có kiểu' }, ...options] : options
})
const sizeOptions = computed(() => typesOfMaterial.value
  .filter((type) => (type.style || NO_STYLE) === pickedStyle.value)
  .sort((left, right) => left.sizeMl - right.sizeMl)
  .map((type) => {
    // Chỉ hiện dung tích + quy cách, VD "330ml — 24 lon/thùng — container 20'" (vỏ / chất liệu / kiểu đã chọn ở trên)
    const details = packagingAdminLabel(type).split(' — ').slice(1)
    return { value: type.code, label: [`${type.sizeMl}ml`, ...details].join(' — ') }
  }))

function pickKind(value: string) {
  pickedKind.value = value
  const materials = materialOptions.value
  pickedMaterial.value = materials.length === 1 ? materials[0].code : ''
  pickStyleDefault()
}

function pickMaterial(value: string) {
  pickedMaterial.value = value
  pickStyleDefault()
}

/** Chỉ có một lựa chọn kiểu thì chọn sẵn; đổi cấp trên thì bỏ dung tích đã chọn. */
function pickStyleDefault() {
  pickedStyle.value = styleOptions.value.length === 1 ? styleOptions.value[0].value : ''
  form.value.packagingType = ''
}

function pickStyle(value: string) {
  pickedStyle.value = value
  form.value.packagingType = sizeOptions.value.length === 1 ? sizeOptions.value[0].value : ''
}

function clearPackaging() {
  pickedKind.value = ''
  pickedMaterial.value = ''
  pickedStyle.value = ''
  form.value.packagingType = ''
}

/** Loại chưa có số liệu container thì vẫn cho nhập tay quy cách đóng gói và MOQ. */
const needsManualPacking = computed(() => !hasContainerSpec(findPackagingType(form.value.packagingType)))
</script>

<template>
  <div class="modal-backdrop" @click.self="emit('close')">
    <form class="editor-modal" @submit.prevent="emit('save')">
      <div class="modal-heading">
        <div>
          <p class="eyebrow">QUẢN LÝ SẢN PHẨM</p>
          <h2>{{ form.id ? 'Chỉnh sửa sản phẩm' : 'Thêm sản phẩm' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>
      <div class="form-grid">
        <label>Mã SKU<input v-model="form.sku" required maxlength="100"></label>
        <label>Tên sản phẩm<input v-model="form.name" required maxlength="255"></label>
        <label>Tên sản phẩm tiếng Anh
          <input v-model="form.nameEn" maxlength="255" placeholder="English product name">
        </label>
        <label>Tên sản phẩm tiếng Trung<input v-model="form.nameZh" maxlength="255"></label>
        <label>
          Slug
          <input v-model="form.slug" required maxlength="255" placeholder="ten-san-pham" @blur="normalizeSlug">
          <small>Tự sinh theo tên sản phẩm. Slug trùng sẽ tự thêm số thứ tự.</small>
        </label>
        <label>Dung tích / quy cách<input v-model="form.volume"></label>
        <div class="full-field product-category-editor">
          <div class="category-editor-heading">
            <strong>Danh mục sản phẩm</strong>
            <button type="button" class="secondary-button" @click="addCategory">+ Thêm danh mục</button>
          </div>
          <p v-if="!categoryOptions.length" class="category-empty">
            Chưa có danh mục hoạt động để chọn.
          </p>
          <div v-for="(category, index) in form.categories" :key="index" class="category-editor-row">
            <label>
              Chọn danh mục
              <select
                v-model.number="category.categoryId"
                required
                @change="setCategoryNames(category.categoryId, index)"
              >
                <option :value="null" disabled>Chọn danh mục</option>
                <option v-for="option in categoryOptions" :key="option.id" :value="option.id">
                  {{ option.name }}{{ option.nameEn ? ` / ${option.nameEn}` : '' }}
                </option>
              </select>
            </label>
            <label>
              Tên hiển thị trên sản phẩm (Tiếng Việt)
              <input v-model="category.categoryName" maxlength="255" :disabled="!category.categoryId">
            </label>
            <label>
              Product category label (English)
              <input v-model="category.categoryNameEn" maxlength="255" :disabled="!category.categoryId">
            </label>
            <label class="check-field">
              <input
                type="radio"
                name="primary-product-category"
                :checked="category.isPrimary"
                @change="setPrimaryCategory(index)"
              >
              Danh mục chính
            </label>
            <button type="button" class="danger-text category-remove" @click="removeCategory(index)">
              Xóa
            </button>
          </div>
        </div>
        <label class="full-field">
          Ảnh đại diện
          <input type="file" accept="image/jpeg,image/png,image/webp,image/gif" @change="onImageSelected">
          <div v-if="form.thumbnailUrl" class="thumbnail-preview">
            <img :src="form.thumbnailUrl" alt="Ảnh đại diện sản phẩm">
            <button type="button" class="danger-text" @click="removeThumbnailImage">Xóa ảnh đại diện</button>
          </div>
          <small v-else>Chưa có ảnh đại diện.</small>
        </label>
        <div class="full-field additional-product-images">
          <strong>Ảnh phụ sản phẩm</strong>
          <input type="file" multiple accept="image/jpeg,image/png,image/webp,image/gif" @change="onAdditionalImagesSelected">
          <div v-if="form.additionalImageUrls.length" class="additional-image-list">
            <div v-for="(imageUrl, index) in form.additionalImageUrls" :key="imageUrl" class="additional-image-item">
              <img :src="imageUrl" alt="">
              <button type="button" class="danger-text" @click="removeAdditionalImage(index)">Xóa</button>
            </div>
          </div>
        </div>
        <label class="full-field">Mô tả ngắn<textarea v-model="form.shortDescription" rows="2"></textarea></label>
        <label class="full-field">Mô tả ngắn tiếng Anh<textarea v-model="form.shortDescriptionEn" rows="2"></textarea></label>
        <label class="full-field">Mô tả ngắn tiếng Trung<textarea v-model="form.shortDescriptionZh" rows="2"></textarea></label>
        <label class="full-field">Mô tả chi tiết<textarea v-model="form.description" rows="4"></textarea></label>
        <label class="full-field">Mô tả chi tiết tiếng Anh<textarea v-model="form.descriptionEn" rows="4"></textarea></label>
        <label class="full-field">Mô tả chi tiết tiếng Trung<textarea v-model="form.descriptionZh" rows="4"></textarea></label>
        <fieldset class="full-field packaging-picker">
          <legend>Bao bì (quy cách đóng gói + MOQ)</legend>
          <div class="packaging-grid">
          <label>
            Loại vỏ
            <select :value="pickedKind" @change="pickKind(($event.target as HTMLSelectElement).value)">
              <option value="">Chưa chọn</option>
              <option v-for="kind in packagingKinds" :key="kind.id" :value="kind.code">{{ kind.name }}</option>
            </select>
          </label>
          <label>
            Chất liệu
            <select :value="pickedMaterial" :disabled="!pickedKind"
              @change="pickMaterial(($event.target as HTMLSelectElement).value)">
              <option value="" disabled>Chọn chất liệu</option>
              <option v-for="material in materialOptions" :key="material.id" :value="material.code">{{ material.name }}</option>
            </select>
          </label>
          <label>
            Kiểu
            <select :value="pickedStyle" :disabled="!pickedMaterial"
              @change="pickStyle(($event.target as HTMLSelectElement).value)">
              <option value="" disabled>Chọn kiểu</option>
              <option v-for="style in styleOptions" :key="style.value" :value="style.value">{{ style.label }}</option>
            </select>
          </label>
          <label>
            Dung tích
            <select v-model="form.packagingType" :disabled="!pickedStyle">
              <option value="" disabled>Chọn dung tích</option>
              <option v-for="size in sizeOptions" :key="size.value" :value="size.value">{{ size.label }}</option>
            </select>
          </label>
          <small>
            <template v-if="form.packagingType">
              Đã chọn: <strong>{{ packagingAdminLabel(findPackagingType(form.packagingType)!) }}</strong>
              · <button type="button" class="link-button" @click="clearPackaging">Bỏ chọn</button>
            </template>
            <template v-else>Chưa chọn — dùng quy cách và MOQ tự nhập bên dưới.</template>
            Có loại container thì trang sản phẩm tự hiện quy cách và MOQ "1 x 20' FCL / SKU". Thêm / sửa ở các mục
            Loại vỏ, Chất liệu, Kiểu bao bì, Dung tích &amp; quy cách.
          </small>
          </div>
        </fieldset>
        <template v-if="needsManualPacking">
          <label>Quy cách đóng gói<input v-model="form.packingSpecification"></label>
          <label>Quy cách đóng gói tiếng Anh<input v-model="form.packingSpecificationEn"></label>
          <label>Quy cách đóng gói tiếng Trung<input v-model="form.packingSpecificationZh"></label>
          <label>Số lượng đặt tối thiểu<input v-model="form.moq"></label>
        </template>
        <label>
          Nguyên liệu
          <select v-model="form.productionModel">
            <option value="">Chưa chọn</option>
            <option v-for="model in props.productionModelOptions" :key="model.id" :value="model.code">
              {{ model.name }}
            </option>
          </select>
          <small>Thêm / sửa ở mục "Nguyên liệu".</small>
        </label>
        <label>
          Hạn sử dụng
          <select v-model="form.shelfLifeMonths">
            <option value="">Chưa chọn</option>
            <option v-for="option in props.shelfLifeOptions" :key="option.id" :value="String(option.months)">
              {{ option.months }} tháng
            </option>
          </select>
          <small>Thêm / sửa ở mục "Hạn sử dụng".</small>
        </label>
        <div class="full-field safety-certificate-editor">
          <strong>Chứng nhận</strong>
          <small>Tick chọn từ thư viện; trang sản phẩm chỉ hiện tên gọn (VD: ISO 22000, HACCP). Thêm chứng nhận mới ở mục "Chứng nhận".</small>
          <div v-if="props.certificationOptions.length" class="certification-picker" role="group"
            aria-label="Chọn chứng nhận từ thư viện">
            <label v-for="certification in props.certificationOptions" :key="certification.id"
              class="certification-option"
              :class="{ 'is-selected': form.certificationIds.includes(certification.id) }">
              <input type="checkbox" :checked="form.certificationIds.includes(certification.id)"
                @change="toggleCertification(certification.id, ($event.target as HTMLInputElement).checked)">
              <img v-if="certification.certificateUrl" :src="certification.certificateUrl" alt="" loading="lazy">
              <span v-else class="certification-option-noimg" aria-hidden="true">✓</span>
              <span>{{ certification.certName }}</span>
            </label>
          </div>
          <small v-else>Thư viện chứng nhận đang trống.</small>
          <input v-model="form.safetyCertificate" maxlength="150" placeholder="Chứng nhận khác ngoài thư viện, VD: FDA (không bắt buộc)"
            aria-label="Chứng nhận khác">
        </div>
        <label class="full-field">Ưu điểm sản phẩm<textarea v-model="form.sellingPoints" rows="2"></textarea></label>
        <label class="full-field">Ưu điểm sản phẩm tiếng Anh<textarea v-model="form.sellingPointsEn" rows="2"></textarea></label>
        <label class="full-field">Ưu điểm sản phẩm tiếng Trung<textarea v-model="form.sellingPointsZh" rows="2"></textarea></label>
        <label>
          Trạng thái
          <select v-model="form.status">
            <option value="DRAFT">Bản nháp</option>
            <option value="ACTIVE">Đang bán</option>
            <option value="INACTIVE">Tạm ẩn</option>
            <option value="OUT_OF_STOCK">Hết hàng</option>
          </select>
        </label>
        <label class="check-field"><input v-model="form.isFeatured" type="checkbox"> Sản phẩm nổi bật</label>
      </div>
      <div class="modal-actions">
        <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
        <button class="primary-button" type="submit">Lưu sản phẩm</button>
      </div>
    </form>
  </div>
</template>

<style scoped>
.product-category-editor {
  display: grid;
  gap: 12px;
}

.category-editor-heading {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.category-editor-row {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: end;
  gap: 12px;
  padding: 14px;
  border: 1px solid #e5ece7;
  border-radius: 10px;
}

.category-empty {
  margin: 0;
  color: #78877d;
  font-size: 12px;
}

.category-remove {
  justify-self: start;
  padding: 8px 0;
  border: 0;
  background: transparent;
  color: #ac5148;
  font: inherit;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
}

.certification-picker {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(190px, 1fr));
  gap: 8px;
}

/* Tiền tố .form-grid để thắng quy tắc chung `.admin-shell .form-grid label/input` */
.form-grid .certification-option {
  display: flex;
  flex-direction: row;
  align-items: center;
  gap: 8px;
  padding: 8px 10px;
  border: 1px solid #e5ece7;
  border-radius: 10px;
  font-size: 13px;
  cursor: pointer;
  transition: border-color 0.2s ease, background-color 0.2s ease;
}

.form-grid .certification-option input {
  flex: 0 0 auto;
  width: auto;
  padding: 0;
  accent-color: #08733c;
}

.form-grid .certification-option.is-selected {
  border-color: #8cc540;
  background: #f4faec;
}

.certification-option img,
.certification-option-noimg {
  flex: 0 0 auto;
  width: 36px;
  height: 36px;
  border-radius: 6px;
  object-fit: contain;
  background: #f5f7f5;
}

.certification-option-noimg {
  display: grid;
  place-items: center;
  color: #08733c;
}

.additional-product-images,
.safety-certificate-editor {
  display: grid;
  gap: 10px;
}

.thumbnail-preview {
  display: flex;
  align-items: center;
  gap: 12px;
  width: fit-content;
  max-width: 100%;
  padding: 8px;
  border: 1px solid #e5ece7;
  border-radius: 10px;
  background: #f8faf8;
}

.thumbnail-preview img {
  width: 150px;
  height: 110px;
  object-fit: contain;
  border-radius: 6px;
  background: #fff;
}

.thumbnail-preview button {
  border: 0;
  background: transparent;
  color: #ac5148;
  font: inherit;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
}

.additional-image-list {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(110px, 1fr));
  gap: 10px;
}

.additional-image-item {
  display: grid;
  gap: 6px;
  padding: 8px;
  border: 1px solid #e5ece7;
  border-radius: 10px;
  text-align: center;
}

.additional-image-item img {
  width: 100%;
  height: 80px;
  object-fit: contain;
  border-radius: 6px;
  background: #f5f7f5;
}

@media (max-width: 520px) {
  .category-editor-row {
    grid-template-columns: 1fr;
  }
}
.packaging-picker {
  margin: 0;
  padding: 12px 14px;
  border: 1px solid #dfe8e2;
  border-radius: 10px;
}

.packaging-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 10px;
}

.packaging-picker legend {
  padding: 0 6px;
  color: #43574b;
  font-size: 12px;
  font-weight: 700;
}

.packaging-picker small {
  grid-column: 1 / -1;
  color: #66776c;
  font-weight: 400;
}

.packaging-picker .link-button {
  padding: 0;
  border: 0;
  background: transparent;
  color: #ac5148;
  font: inherit;
  font-weight: 700;
  cursor: pointer;
}

@media (max-width: 700px) {
  .packaging-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
