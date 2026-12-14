<script setup lang="ts">
import { ref } from 'vue'
import { formatDate, statusLabel } from '../shared/utils'
import type { ApplicationReviewForm } from '../shared/form-types'
import type { Applicant, Recruitment } from '../shared/types'

const props = defineProps<{
  applicant: Applicant
  recruitment: Recruitment | null
}>()
const form = defineModel<ApplicationReviewForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  downloadCv: [applicant: Applicant]
  previewCv: [applicant: Applicant]
  save: []
}>()
const recruitmentDetailsOpen = ref(false)

function employmentTypeLabel(type: Recruitment['employmentType']) {
  const labels: Record<Recruitment['employmentType'], string> = {
    FULL_TIME: 'Toàn thời gian',
    PART_TIME: 'Bán thời gian',
    CONTRACT: 'Hợp đồng',
    INTERN: 'Thực tập'
  }
  return labels[type]
}

function salaryRangeLabel(item: Recruitment) {
  const formatSalary = (value: number) => `${new Intl.NumberFormat('vi-VN').format(value)} đ`
  if (item.salaryMin != null && item.salaryMax != null) {
    return `${formatSalary(item.salaryMin)} – ${formatSalary(item.salaryMax)}`
  }
  if (item.salaryMin != null) return `Từ ${formatSalary(item.salaryMin)}`
  if (item.salaryMax != null) return `Đến ${formatSalary(item.salaryMax)}`
  return 'Thỏa thuận'
}
</script>

<template>
  <div class="modal-backdrop" @click.self="emit('close')">
    <section class="detail-modal" role="dialog" aria-modal="true" aria-labelledby="applicant-detail-title">
      <div class="modal-heading">
        <div><p class="eyebrow">HỒ SƠ ỨNG TUYỂN</p><h2 id="applicant-detail-title">{{ props.applicant.fullName }}</h2></div>
        <button type="button" class="close-button" aria-label="Đóng hồ sơ" @click="emit('close')">×</button>
      </div>
      <div class="detail-grid">
        <div><small>Email</small><a :href="`mailto:${props.applicant.email}`">{{ props.applicant.email }}</a></div>
        <div><small>Điện thoại</small><a :href="`tel:${props.applicant.phone}`">{{ props.applicant.phone }}</a></div>
        <div><small>Mã vị trí</small><strong>#{{ props.applicant.recruitmentId }}</strong></div>
        <div><small>Ngày nhận</small><strong>{{ formatDate(props.applicant.appliedAt) }}</strong></div>
      </div>
      <div class="position-summary">
        <div>
          <small>Vị trí ứng tuyển</small>
          <strong>{{ props.recruitment?.positionName || `Vị trí #${props.applicant.recruitmentId}` }}</strong>
          <span v-if="props.recruitment">{{ props.recruitment.positionCode }} · {{ props.recruitment.department || 'Chưa phân phòng ban' }}</span>
        </div>
        <button type="button" class="secondary-button" @click="recruitmentDetailsOpen = true">Chi tiết vị trí</button>
      </div>
      <div class="detail-block"><small>Thư giới thiệu</small><p>{{ props.applicant.coverLetter || 'Ứng viên không để lại lời nhắn.' }}</p></div>
      <div v-if="props.applicant.hasCv" class="cv-actions">
        <button type="button" class="secondary-button" @click="emit('previewCv', props.applicant)">Xem trước CV</button>
        <button type="button" class="secondary-button" @click="emit('downloadCv', props.applicant)">Tải hồ sơ CV</button>
      </div>
      <div class="form-grid review-fields">
        <label>
          Trạng thái
          <select v-model="form.status">
            <option value="NEW">Mới</option>
            <option value="REVIEWING">Đang xem</option>
            <option value="INTERVIEW">Phỏng vấn</option>
            <option value="ACCEPTED">Đã nhận</option>
            <option value="REJECTED">Từ chối</option>
            <option value="WITHDRAWN">Đã rút</option>
          </select>
        </label>
        <label class="full-field">Ghi chú nội bộ<textarea v-model="form.internalNote" rows="3"></textarea></label>
      </div>
      <div class="modal-actions">
        <button type="button" class="secondary-button" @click="emit('close')">Đóng</button>
        <button class="primary-button" type="button" @click="emit('save')">Lưu cập nhật</button>
      </div>
    </section>

    <div v-if="recruitmentDetailsOpen" class="position-detail-backdrop" @click.self="recruitmentDetailsOpen = false">
      <section class="detail-modal position-detail-modal" role="dialog" aria-modal="true" aria-labelledby="position-detail-title">
        <div class="modal-heading">
          <div><p class="eyebrow">CHI TIẾT VỊ TRÍ ỨNG TUYỂN</p><h2 id="position-detail-title">{{ props.recruitment?.positionName || 'Thông tin vị trí' }}</h2></div>
          <button type="button" class="close-button" aria-label="Đóng chi tiết vị trí" @click="recruitmentDetailsOpen = false">×</button>
        </div>
        <template v-if="props.recruitment">
          <div class="detail-grid">
            <div><small>Mã vị trí</small><strong>{{ props.recruitment.positionCode }}</strong></div>
            <div><small>Phòng ban</small><strong>{{ props.recruitment.department || '—' }}</strong></div>
            <div><small>Địa điểm</small><strong>{{ props.recruitment.location || '—' }}</strong></div>
            <div><small>Hình thức</small><strong>{{ employmentTypeLabel(props.recruitment.employmentType) }}</strong></div>
            <div><small>Số lượng</small><strong>{{ props.recruitment.quantity }} người</strong></div>
            <div><small>Mức lương</small><strong>{{ salaryRangeLabel(props.recruitment) }}</strong></div>
            <div><small>Hạn nhận hồ sơ</small><strong>{{ props.recruitment.deadline || '—' }}</strong></div>
            <div><small>Trạng thái</small><span class="status-pill" :class="props.recruitment.status.toLowerCase()">{{ statusLabel(props.recruitment.status) }}</span></div>
          </div>
          <div class="detail-block"><small>Yêu cầu công việc</small><p>{{ props.recruitment.requirements || 'Chưa cập nhật.' }}</p></div>
          <div class="detail-block"><small>Quyền lợi</small><p>{{ props.recruitment.benefits || 'Chưa cập nhật.' }}</p></div>
        </template>
        <p v-else class="position-missing">Không tìm thấy thông tin vị trí #{{ props.applicant.recruitmentId }}.</p>
        <div class="modal-actions"><button type="button" class="secondary-button" @click="recruitmentDetailsOpen = false">Đóng</button></div>
      </section>
    </div>
  </div>
</template>
