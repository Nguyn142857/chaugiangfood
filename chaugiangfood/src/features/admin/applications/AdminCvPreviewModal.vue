<script setup lang="ts">
import type { Applicant } from '../shared/types'

defineProps<{
  loading: boolean
  error: string
  url: string
  format: 'pdf' | 'word' | null
  applicant: Applicant | null
}>()

const emit = defineEmits<{
  close: []
  download: [applicant: Applicant]
  retry: [applicant: Applicant]
}>()
</script>

<template>
  <div class="cv-preview-backdrop" @click.self="emit('close')">
    <section class="cv-preview-modal" role="dialog" aria-modal="true" aria-labelledby="cv-preview-title">
      <header class="cv-preview-header">
        <div>
          <p class="eyebrow">XEM HỒ SƠ ỨNG TUYỂN</p>
          <h2 id="cv-preview-title">{{ applicant?.fullName || 'Hồ sơ CV' }}</h2>
        </div>
        <button type="button" class="close-button" aria-label="Đóng xem trước" @click="emit('close')">×</button>
      </header>
      <div class="cv-preview-body">
        <p v-if="loading" class="cv-preview-message" role="status">Đang tải hồ sơ...</p>
        <div v-else-if="error" class="cv-preview-message cv-preview-error" role="alert">
          <p>{{ error }}</p>
          <button v-if="applicant" type="button" class="secondary-button" @click="emit('retry', applicant)">Thử lại</button>
        </div>
        <iframe v-else-if="format === 'pdf'" class="cv-preview-frame" :src="url" title="Xem trước hồ sơ PDF" />
        <div v-else-if="format === 'word'" class="cv-preview-message">
          <i class="bi bi-file-earmark-word"></i>
          <strong>Trình duyệt không hỗ trợ xem trước file Word.</strong>
          <span>Tải file xuống để mở bằng ứng dụng đọc DOC/DOCX.</span>
        </div>
      </div>
      <footer v-if="format && applicant && !error" class="cv-preview-footer">
        <button type="button" class="secondary-button" @click="emit('download', applicant)">
          {{ format === 'word' ? 'Tải file Word' : 'Tải hồ sơ CV' }}
        </button>
      </footer>
    </section>
  </div>
</template>
