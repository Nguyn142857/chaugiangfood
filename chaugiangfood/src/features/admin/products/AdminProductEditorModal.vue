<script setup lang="ts">
import { watch } from 'vue'
import type { ProductEditorForm } from '../shared/form-types'
import type { ProductCategoryOption } from '../shared/types'

const props = defineProps<{
  categoryOptions: ProductCategoryOption[]
}>()
const form = defineModel<ProductEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
  'upload-image': [file: File]
  'upload-additional-images': [files: File[]]
}>()

let previousName = ''

function toSlug(value: string) {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
}

watch(() => form.value.name, (name) => {
  if (form.value.id === 0) {
    const previousSlug = toSlug(previousName)
    if (!form.value.slug || form.value.slug === previousSlug) {
      form.value.slug = toSlug(name)
    }
  }
  previousName = name
})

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

function removeAdditionalImage(index: number) {
  form.value.additionalImageUrls.splice(index, 1)
}

function removeThumbnailImage() {
  form.value.thumbnailUrl = ''
}

function addCategory() {
  form.value.categories.push({
    categoryId: null,
    categoryName: '',
    categoryNameEn: '',
    isPrimary: form.value.categories.length === 0
  })
}

function setCategoryNames(categoryId: number | null, index: number) {
  const option = props.categoryOptions.find((item) => item.id === categoryId)
  const category = form.value.categories[index]
  if (!category || !option) return

  category.categoryName = option.name
  category.categoryNameEn = option.nameEn || ''
}

function setPrimaryCategory(index: number) {
  form.value.categories.forEach((category, categoryIndex) => {
    category.isPrimary = categoryIndex === index
  })
}

function removeCategory(index: number) {
  const [removed] = form.value.categories.splice(index, 1)
  if (removed?.isPrimary && form.value.categories.length) {
    form.value.categories[0].isPrimary = true
  }
}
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
        <label>
          Slug
          <input v-model="form.slug" required maxlength="255" placeholder="ten-san-pham">
          <small>Slug tự sinh theo tên sản phẩm. Slug trùng sẽ tự thêm số thứ tự.</small>
        </label>
        <label>Nhà sản xuất<input v-model="form.manufacturer"></label>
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
        <label class="full-field">Mô tả chi tiết<textarea v-model="form.description" rows="4"></textarea></label>
        <label class="full-field">Mô tả chi tiết tiếng Anh<textarea v-model="form.descriptionEn" rows="4"></textarea></label>
        <label class="full-field">Nguyên liệu<textarea v-model="form.rawMaterials" rows="2"></textarea></label>
        <label class="full-field">Nguyên liệu tiếng Anh<textarea v-model="form.rawMaterialsEn" rows="2"></textarea></label>
        <label>Quy cách đóng gói<input v-model="form.packingSpecification"></label>
        <label>Chứng nhận an toàn<input v-model="form.safetyCertificate" maxlength="150"></label>
        <label>Nơi sản xuất<input v-model="form.placeOfOrigin"></label>
        <label>Hạn sử dụng<input v-model="form.shelfLife"></label>
        <label class="full-field">Điểm bán<textarea v-model="form.salesLocations" rows="2"></textarea></label>
        <label class="full-field">Ưu điểm sản phẩm<textarea v-model="form.sellingPoints" rows="2"></textarea></label>
        <label class="full-field">Ưu điểm sản phẩm tiếng Anh<textarea v-model="form.sellingPointsEn" rows="2"></textarea></label>
        <label>Điều khoản thanh toán<input v-model="form.paymentTerms"></label>
        <label>Số lượng đặt tối thiểu<input v-model="form.moq"></label>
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

.additional-product-images {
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
</style>
