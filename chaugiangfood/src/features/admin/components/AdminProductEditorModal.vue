<script setup lang="ts">
import type { ProductEditorForm } from '../form-types'

const form = defineModel<ProductEditorForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()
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
        <label>Tên tiếng Anh<input v-model="form.nameEn"></label>
        <label>Slug<input v-model="form.slug" required maxlength="255"></label>
        <label>Giá bán<input v-model="form.price" type="number" min="0" step="1000"></label>
        <label>Tồn kho<input v-model="form.stockQuantity" type="number" min="0" required></label>
        <label>Nhà sản xuất<input v-model="form.manufacturer"></label>
        <label>Dung tích / quy cách<input v-model="form.volume"></label>
        <label class="full-field">Ảnh đại diện (URL)<input v-model="form.thumbnailUrl" type="url"></label>
        <label class="full-field">Mô tả ngắn<textarea v-model="form.shortDescription" rows="2"></textarea></label>
        <label class="full-field">Mô tả ngắn tiếng Anh<textarea v-model="form.shortDescriptionEn" rows="2"></textarea></label>
        <label class="full-field">Mô tả chi tiết<textarea v-model="form.description" rows="4"></textarea></label>
        <label class="full-field">Mô tả chi tiết tiếng Anh<textarea v-model="form.descriptionEn" rows="4"></textarea></label>
        <label class="full-field">Nguyên liệu<textarea v-model="form.rawMaterials" rows="2"></textarea></label>
        <label class="full-field">Nguyên liệu tiếng Anh<textarea v-model="form.rawMaterialsEn" rows="2"></textarea></label>
        <label>Quy cách đóng gói<input v-model="form.packingSpecification"></label>
        <label>Chứng nhận an toàn<input v-model="form.safetyCertificate"></label>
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
