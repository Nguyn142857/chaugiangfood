<script setup lang="ts">
import { ref } from 'vue'

const isOpen = ref(false)
const question = ref('')
const submitted = ref(false)

const faqs = [
  {
    q: 'Làm sao liên hệ hỗ trợ nhanh?',
    a: 'Bạn có thể gửi câu hỏi trực tiếp tại đây hoặc liên hệ qua mục Liên hệ của công ty.'
  },
  {
    q: 'Thời gian phản hồi yêu cầu là bao lâu?',
    a: 'Đội ngũ sẽ phản hồi trong giờ làm việc sớm nhất.'
  }
]

function togglePanel() {
  isOpen.value = !isOpen.value
  submitted.value = false
}

function handleSubmit() {
  if (!question.value.trim()) return
  submitted.value = true
  question.value = ''
}
</script>

<template>
  <div class="qa-widget">
    <div v-if="isOpen" class="qa-panel shadow border rounded-3 bg-white p-3 mb-2">
      <div class="d-flex justify-content-between align-items-center pb-2 mb-2 border-bottom">
        <strong class="text-dark">Hỏi đáp nhanh</strong>
        <button
          type="button"
          class="btn-close"
          aria-label="Đóng khung hỏi đáp"
          @click="togglePanel"
        />
      </div>

      <div class="qa-faq-list mb-3">
        <div v-for="(item, index) in faqs" :key="index" class="mb-2 small">
          <div class="fw-semibold text-dark">{{ item.q }}</div>
          <div class="text-muted">{{ item.a }}</div>
        </div>
      </div>

      <form @submit.prevent="handleSubmit">
        <label class="form-label small fw-semibold text-dark mb-1">Gửi câu hỏi của bạn</label>
        <textarea
          v-model="question"
          class="form-control form-control-sm mb-2"
          rows="2"
          placeholder="Nhập nội dung cần giải đáp..."
          required
        />
        <button type="submit" class="btn btn-primary btn-sm w-100">Gửi câu hỏi</button>
        <div v-if="submitted" class="alert alert-success py-1 px-2 mt-2 mb-0 small">
          Đã ghi nhận câu hỏi của bạn.
        </div>
      </form>
    </div>

    <button
      type="button"
      class="qa-fab btn btn-primary rounded-circle shadow d-inline-flex align-items-center justify-content-center"
      aria-label="Mở hỏi đáp"
      :aria-expanded="isOpen"
      @click="togglePanel"
    >
      <i class="bi bi-question-lg fs-4" />
    </button>
  </div>
</template>

<style scoped>
.qa-widget {
  position: fixed;
  right: 24px;
  bottom: 24px;
  z-index: 1050;
}

.qa-fab {
  width: 56px;
  height: 56px;
}

.qa-panel {
  width: 320px;
  max-width: calc(100vw - 32px);
}
</style>