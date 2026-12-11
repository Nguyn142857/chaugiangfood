<script setup lang="ts">
import { reactive, ref } from 'vue'
import contactBackground from '../../../assets/social image - square/Artboard 1-100.jpg'

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const mapSrc =
  'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3917.4977238616325!2d106.5376515!3d10.925725199999999!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3174d54f5b284dd9%3A0x8a2b57778172399f!2zQ8O0bmcgdHkgVE5ISCBDaOG6vyBCaeG6v24gTMawxqFuZyBUaOG7sWMgVGjhu7FjIFBo4bqpbSBUaMawxqFuZyBN4bqhaSBDaMOidSBHaWFuZw!5e0!3m2!1svi!2s!4v1796633510320!5m2!1svi!2s'

interface ContactForm {
  fullName: string
  companyName: string
  email: string
  phone: string
  inquiryType: string
  message: string
}

const form = reactive<ContactForm>({
  fullName: '',
  companyName: '',
  email: '',
  phone: '',
  inquiryType: 'OEM / ODM Private Label',
  message: ''
})

const submitting = ref(false)
const submitted = ref(false)
const submissionId = ref<number | null>(null)
const errorMessage = ref('')

const isValidEmail = (email: string) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)

async function handleSubmit() {
  errorMessage.value = ''
  submitted.value = false
  submissionId.value = null

  if (!form.fullName.trim() || !form.phone.trim() || !form.email.trim() || !form.message.trim()) {
    errorMessage.value = 'Vui lòng nhập họ tên, số điện thoại, email và nội dung lời nhắn.'
    return
  }

  if (!isValidEmail(form.email.trim())) {
    errorMessage.value = 'Vui lòng nhập địa chỉ email hợp lệ.'
    return
  }

  submitting.value = true
  try {
    const payload = {
      fullName: form.fullName.trim(),
      phone: form.phone.trim(),
      email: form.email.trim(),
      subject: form.inquiryType,
      supportInfo: [
        form.companyName.trim() ? `Company / Brand: ${form.companyName.trim()}` : '',
        `Inquiry type: ${form.inquiryType}`,
        form.message.trim()
      ]
        .filter(Boolean)
        .join('\n\n'),
      sourcePage: '/contact'
    }

    const response = await fetch(`${apiBaseUrl}/api/contacts`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    })

    if (!response.ok) {
      const responseText = await response.text()
      let serverMessage = ''
      if (responseText) {
        try {
          const body = JSON.parse(responseText) as { message?: string; detail?: string }
          serverMessage = body.message || body.detail || ''
        } catch {
          serverMessage = ''
        }
      }
      throw new Error(
        serverMessage ||
          (response.status === 400
            ? 'Thông tin gửi lên chưa hợp lệ. Vui lòng kiểm tra lại các trường bắt buộc.'
            : `Gửi liên hệ thất bại (HTTP ${response.status}). Vui lòng thử lại sau.`)
      )
    }

    const result = (await response.json()) as { id?: number }
    if (typeof result.id !== 'number' || !Number.isInteger(result.id)) {
      throw new Error(
        'Máy chủ chưa xác nhận mã liên hệ. Vui lòng liên hệ trực tiếp với chúng tôi.'
      )
    }

    submitted.value = true
    submissionId.value = result.id
    form.fullName = ''
    form.companyName = ''
    form.email = ''
    form.phone = ''
    form.inquiryType = 'OEM / ODM Private Label'
    form.message = ''
  } catch (error) {
    errorMessage.value =
      error instanceof TypeError
        ? 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra backend và thử lại.'
        : error instanceof Error
          ? error.message
          : 'Không thể gửi lời nhắn lúc này. Vui lòng thử lại sau.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <main class="contact-page">
    <!-- <nav class="breadcrumbs" aria-label="Điều hướng">
      <div class="container breadcrumbs-inner">
        <router-link :to="{ name: 'home' }"><i class="fa-solid fa-house"></i></router-link>
        <span class="breadcrumbs-separator" aria-hidden="true">/</span>
        <span aria-current="page">CONTACT US</span>
      </div>
    </nav> -->

    <!-- Hero Contact Section với form & nền quảng cáo -->
    <section id="contact-section" class="contact-section" aria-labelledby="contact-page-heading">
      <div class="contact-background" :style="{ backgroundImage: `url(${contactBackground})` }"></div>
      <div class="container contact-container">
        <div class="contact-copy">
          <span class="eyebrow light">Let’s work together</span>
          <h1 id="contact-page-heading">Have a beverage idea?</h1>
          <p>
            Tell us what you need and our team will help you explore the right formula,
            packaging and production solution.
          </p>
        </div>

        <form class="contact-form" @submit.prevent="handleSubmit" novalidate>
          <div class="form-row">
            <label for="contact-fullname">
              <span>Full Name <strong class="required">*</strong></span>
              <input
                id="contact-fullname"
                v-model="form.fullName"
                type="text"
                placeholder="Enter your name"
                maxlength="255"
                autocomplete="name"
                required
              />
            </label>

            <label for="contact-company">
              <span>Company / Brand Name</span>
              <input
                id="contact-company"
                v-model="form.companyName"
                type="text"
                placeholder="Enter your company name"
              />
            </label>
          </div>

          <div class="form-row">
            <label for="contact-email">
              <span>Email Address <strong class="required">*</strong></span>
              <input
                id="contact-email"
                v-model="form.email"
                type="email"
                placeholder="name@company.com"
                maxlength="190"
                autocomplete="email"
                required
              />
            </label>

            <label for="contact-phone">
              <span>Phone / WhatsApp <strong class="required">*</strong></span>
              <input
                id="contact-phone"
                v-model="form.phone"
                type="tel"
                placeholder="+1 234 567 890"
                maxlength="25"
                autocomplete="tel"
                required
              />
            </label>
          </div>

          <label for="contact-inquiry">
            <span>Inquiry Type</span>
            <select id="contact-inquiry" v-model="form.inquiryType">
              <option value="OEM / ODM Private Label">OEM / ODM Private Label</option>
              <option value="Wholesale & Bulk Distribution">Wholesale &amp; Bulk Distribution</option>
              <option value="Product Catalog & Samples">Product Catalog &amp; Samples</option>
              <option value="Other Inquiry">Other Inquiry</option>
            </select>
          </label>

          <label for="contact-message">
            <span>Message <strong class="required">*</strong></span>
            <textarea
              id="contact-message"
              v-model="form.message"
              rows="5"
              placeholder="Tell us about your project"
              required
            ></textarea>
          </label>

          <p v-if="errorMessage" class="form-feedback error-feedback" role="alert">
            {{ errorMessage }}
          </p>
          <p v-if="submitted" class="form-feedback success-feedback" role="status">
            Đã gửi thành công. Mã liên hệ của bạn là #{{ submissionId }}. Bộ phận kinh doanh sẽ sớm liên hệ.
          </p>

          <button type="submit" :disabled="submitting">
            {{ submitting ? 'Sending...' : 'Send Inquiry' }}
          </button>
        </form>
      </div>
    </section>

  </main>
</template>

<style scoped>
.contact-page {
  --green: #05733b;
  --lime: #8cc540;
  --lime-dark: #74ae28;
  --lime-soft: #b7ea6c;
  --ink: #173225;
  --body-copy: #354c40;
  --paper: #f6f8f3;
  color: var(--body-copy);
  background: #ffffff;
}

.contact-page :deep(.container) {
  max-width: 1920px;
}

.breadcrumbs {
  padding: 14px 0;
  background: #ffffff;
  border-bottom: 1px solid #e6eee4;
}

.breadcrumbs-inner {
  display: flex;
  align-items: center;
  gap: 0.55rem;
  color: var(--green);
  font-size: 0.82rem;
  font-weight: 700;
  letter-spacing: 0.1em;
}

.breadcrumbs a {
  color: #53645a;
  text-decoration: none;
}

.breadcrumbs a:hover {
  color: var(--green);
  text-decoration: underline;
}

.breadcrumbs-separator {
  color: #a7b3a9;
}

.eyebrow {
  display: inline-block;
  color: var(--lime-dark);
  font-size: 1.1rem;
  font-weight: 800;
  letter-spacing: 0.16em;
  text-transform: uppercase;
}

.eyebrow.light {
  color: var(--lime-soft);
}

/* Section Form + Background quảng cáo */
.contact-section {
  position: relative;
  overflow: hidden;
  min-height: 1180px;
  display: flex;
  align-items: flex-start;
  padding-top: 48px;
  padding-bottom: 96px;
  background: transparent;
}

.contact-background {
  position: absolute;
  inset: 0;
  background-position: center;
  background-size: cover;
  background-repeat: no-repeat;
  opacity: 1;
}

.contact-container {
  position: relative;
  z-index: 1;
  width: 100%;
  display: grid;
  grid-template-columns: minmax(280px, 0.75fr) minmax(440px, 1fr);
  gap: 72px;
  align-items: start;
}

.contact-copy {
  padding-top: 96px;
  color: #ffffff;
  text-shadow: 0 2px 14px rgba(0, 0, 0, 0.45);
}

.contact-copy h1 {
  margin: 12px 0 20px;
  color: #ffffff;
  font-size: clamp(2.4rem, 5vw, 4.8rem);
  font-weight: 800;
  line-height: 1.12;
  letter-spacing: -0.035em;
}

.contact-copy p {
  color: #ffffff;
  font-size: 1.08rem;
  line-height: 1.75;
}

.contact-form {
  display: grid;
  gap: 18px;
  padding: clamp(24px, 4vw, 42px);
  border-radius: 24px;
}

.form-row {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 18px;
}

.contact-form label {
  display: grid;
  gap: 8px;
  color: #ffffff;
  text-shadow: 0 1px 6px rgba(0, 0, 0, 0.65);
  font-size: 0.85rem;
  font-weight: 800;
}

.required {
  color: #ff8a7a;
}

.contact-form input,
.contact-form select,
.contact-form textarea {
  width: 100%;
  padding: 13px 14px;
  border: 1px solid #cad8cb;
  border-radius: 10px;
  outline: none;
  background: #ffffff;
  color: var(--ink);
  font: inherit;
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
}

.contact-form input:focus,
.contact-form select:focus,
.contact-form textarea:focus {
  border-color: var(--green);
  box-shadow: 0 0 0 3px rgba(5, 115, 59, 0.14);
}

.contact-form textarea {
  resize: vertical;
  min-height: 120px;
}

.contact-form button {
  padding: 14px 22px;
  border: 0;
  border-radius: 999px;
  color: #ffffff;
  background: var(--green);
  font-weight: 800;
  cursor: pointer;
  transition: background-color 0.2s ease, transform 0.2s ease;
}

.contact-form button:hover:not(:disabled) {
  background: #045d31;
  transform: translateY(-1px);
}

.contact-form button:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.form-feedback {
  margin: 0;
  padding: 12px 14px;
  border-radius: 10px;
  font-size: 0.88rem;
  font-weight: 700;
}

.error-feedback {
  color: #8e1c1c;
  background: rgba(254, 233, 233, 0.96);
  border: 1px solid #f2c7c2;
}

.success-feedback {
  color: #155c30;
  background: rgba(229, 246, 233, 0.96);
  border: 1px solid #c7e2be;
}

/* Section Direct Contact + Map */
.contact-details-section {
  padding: 80px 0;
  background: #ffffff;
}

.contact-details-grid {
  display: grid;
  grid-template-columns: minmax(0, 0.85fr) minmax(0, 1.15fr);
  gap: 32px;
  align-items: stretch;
}

.contact-info-card {
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 24px;
  padding: clamp(28px, 4vw, 44px);
  border: 1px solid #cce3d3;
  border-radius: 24px;
  background: #eaf4ed;
  box-shadow: 0 16px 36px rgba(5, 115, 59, 0.08);
}

.contact-info-card h2 {
  margin: 8px 0 4px;
  color: var(--green);
  font-size: clamp(1.8rem, 3vw, 2.5rem);
  font-weight: 800;
  letter-spacing: -0.03em;
}

.info-subtitle {
  margin: 0;
  color: var(--lime-dark);
  font-size: 0.95rem;
  font-weight: 700;
}

.info-list {
  margin: 0;
  padding: 0;
  list-style: none;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.info-item {
  display: flex;
  align-items: flex-start;
  gap: 14px;
}

.info-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 42px;
  height: 42px;
  flex-shrink: 0;
  border-radius: 12px;
  background: #ffffff;
  border: 1px solid #cce3d3;
  color: var(--green);
}

.info-item strong {
  display: block;
  margin-bottom: 4px;
  color: var(--ink);
  font-size: 0.98rem;
}

.info-item p {
  margin: 0;
  color: var(--body-copy);
  font-size: 0.95rem;
  line-height: 1.6;
}

.info-item a {
  color: var(--green);
  font-weight: 700;
  text-decoration: none;
}

.info-item a:hover {
  text-decoration: underline;
}

.map-card {
  min-height: 420px;
  width: 100%;
  overflow: hidden;
  border: 1px solid #cce3d3;
  border-radius: 24px;
  background: #ffffff;
  box-shadow: 0 16px 36px rgba(5, 115, 59, 0.08);
}

.map-card iframe {
  display: block;
  width: 100%;
  height: 100%;
  min-height: 420px;
  border: 0;
}

@media (max-width: 991.98px) {
  .contact-container,
  .contact-details-grid {
    grid-template-columns: 1fr;
    gap: 40px;
  }

  .contact-copy {
    padding-top: 0;
  }

  .form-row {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 575.98px) {
  .contact-section {
    padding-top: 40px;
    padding-bottom: 64px;
    min-height: auto;
  }

  .form-row {
    grid-template-columns: 1fr;
  }

  .contact-details-section {
    padding: 56px 0;
  }

  .map-card,
  .map-card iframe {
    min-height: 300px;
  }
}
</style>