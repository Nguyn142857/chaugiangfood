<script setup lang="ts">
import type { RecruitmentEditorForm } from '../shared/form-types'

const form = defineModel<RecruitmentEditorForm>('form', { required: true })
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
          <p class="eyebrow">QUẢN LÝ TUYỂN DỤNG</p>
          <h2>{{ form.id ? 'Chỉnh sửa vị trí' : 'Tạo vị trí tuyển dụng' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng" @click="emit('close')">×</button>
      </div>
      <div class="form-grid">
        <label>Mã vị trí<input v-model="form.positionCode" required maxlength="50"></label>
        <label>Tên vị trí<input v-model="form.positionName" required></label>
        <label>Tên vị trí tiếng Anh<input v-model="form.positionNameEn"></label>
        <label>Tên vị trí tiếng Trung<input v-model="form.positionNameZh"></label>
        <label>Phòng ban<input v-model="form.department"></label>
        <label>Địa điểm<input v-model="form.location"></label>
        <label>
          Hình thức
          <select v-model="form.employmentType">
            <option value="FULL_TIME">Toàn thời gian</option>
            <option value="PART_TIME">Bán thời gian</option>
            <option value="CONTRACT">Hợp đồng</option>
            <option value="INTERN">Thực tập</option>
          </select>
        </label>
        <label>Số lượng<input v-model="form.quantity" type="number" min="1" required></label>
        <label>Lương tối thiểu<input v-model="form.salaryMin" type="number" min="0" step="100000"></label>
        <label>Lương tối đa<input v-model="form.salaryMax" type="number" min="0" step="100000"></label>
        <label>Hạn nhận hồ sơ<input v-model="form.deadline" type="date"></label>
        <label>
          Trạng thái
          <select v-model="form.status">
            <option value="DRAFT">Bản nháp</option>
            <option value="OPEN">Đang tuyển</option>
            <option value="CLOSED">Đã đóng</option>
          </select>
        </label>
        <label class="full-field">Yêu cầu công việc<textarea v-model="form.requirements" rows="4" required></textarea></label>
        <label class="full-field">Yêu cầu công việc tiếng Anh<textarea v-model="form.requirementsEn" rows="4"></textarea></label>
        <label class="full-field">Yêu cầu công việc tiếng Trung<textarea v-model="form.requirementsZh" rows="4"></textarea></label>
        <label class="full-field">Quyền lợi<textarea v-model="form.benefits" rows="4" required></textarea></label>
        <label class="full-field">Quyền lợi tiếng Anh<textarea v-model="form.benefitsEn" rows="4"></textarea></label>
        <label class="full-field">Quyền lợi tiếng Trung<textarea v-model="form.benefitsZh" rows="4"></textarea></label>
      </div>
      <div class="modal-actions">
        <button type="button" class="secondary-button" @click="emit('close')">Hủy</button>
        <button class="primary-button" type="submit">Lưu vị trí</button>
      </div>
    </form>
  </div>
</template>
