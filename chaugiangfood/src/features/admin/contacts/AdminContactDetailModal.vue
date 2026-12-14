<script setup lang="ts">
import { formatDate } from '../shared/utils'
import type { ContactReviewForm } from '../shared/form-types'
import type { Contact } from '../shared/types'

const props = defineProps<{ contact: Contact }>()
const form = defineModel<ContactReviewForm>('form', { required: true })
const emit = defineEmits<{
  close: []
  save: []
}>()
</script>

<template>
  <div class="modal-backdrop" @click.self="emit('close')">
    <section class="detail-modal" role="dialog" aria-modal="true" aria-labelledby="contact-detail-title">
      <div class="modal-heading">
        <div><p class="eyebrow">PHẢN HỒI KHÁCH HÀNG</p><h2 id="contact-detail-title">{{ props.contact.fullName }}</h2></div>
        <button type="button" class="close-button" aria-label="Đóng phản hồi" @click="emit('close')">×</button>
      </div>
      <div class="detail-grid">
        <div><small>Email</small><a v-if="props.contact.email" :href="`mailto:${props.contact.email}`">{{ props.contact.email }}</a><strong v-else>—</strong></div>
        <div><small>Điện thoại</small><a :href="`tel:${props.contact.phone}`">{{ props.contact.phone }}</a></div>
        <div><small>Tiêu đề</small><strong>{{ props.contact.subject || 'Không có' }}</strong></div>
        <div><small>Ngày gửi</small><strong>{{ formatDate(props.contact.sentAt) }}</strong></div>
      </div>
      <div class="detail-block"><small>Nội dung khách gửi</small><p>{{ props.contact.supportInfo }}</p></div>
      <div class="form-grid review-fields">
        <label>
          Trạng thái
          <select v-model="form.status">
            <option value="UNANSWERED">Chưa trả lời</option>
            <option value="PROCESSING">Đang xử lý</option>
            <option value="ANSWERED">Đã phản hồi</option>
            <option value="CLOSED">Đã đóng</option>
          </select>
        </label>
        <label class="full-field">Nội dung phản hồi / ghi chú<textarea v-model="form.responseNote" rows="4"></textarea></label>
      </div>
      <div class="modal-actions">
        <button type="button" class="secondary-button" @click="emit('close')">Đóng</button>
        <button class="primary-button" type="button" @click="emit('save')">Lưu cập nhật</button>
      </div>
    </section>
  </div>
</template>
