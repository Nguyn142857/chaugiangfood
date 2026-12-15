<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import ContactBackground from '../components/Contactbanner.vue'
const { t } = useI18n()
const googleMapsUrl =
    'https://www.google.com/maps/place/C%C3%B4ng+ty+TNHH+Ch%E1%BA%BF+Bi%E1%BA%BFn+L%C6%B0%C6%A1ng+Th%E1%BB%B1c+Th%E1%BB%B1c+Ph%E1%BA%A9m+Th%C6%B0%C6%A1ng+M%E1%BA%A1i+Ch%C3%A2u+Giang/@10.9255145,106.5359885,17z'
const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const mapSrc = 'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3917.4977238616325!2d106.5376515!3d10.925725199999999!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3174d54f5b284dd9%3A0x8a2b57778172399f!2zQ8O0bmcgdHkgVE5ISCBDaOG6vyBCaeG6v24gTMawxqFuZyBUaOG7sWMgVGjhu7FjIFBo4bqpbSBUaMawxqFuZyBN4bqhaSBDaMOidSBHaWFuZw!5e0!3m2!1svi!2s!4v1796633510320!5m2!1svi!2s'

interface InquiryOption {
    value: string
    label: string
    icon: 'factory' | 'truck' | 'catalog' | 'chat'
}

const inquiryOptions: InquiryOption[] = [
    { value: 'OEM / ODM Private Label', label: 'OEM / ODM Private Label', icon: 'factory' },
    { value: 'Product Catalog & Samples', label: 'Product Catalog & Samples', icon: 'catalog' },
    { value: 'Wholesale & Bulk Distribution', label: 'Wholesale & Bulk Distribution', icon: 'truck' },
    { value: 'Other Inquiry', label: 'Other Inquiry', icon: 'chat' }
]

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
    inquiryType: inquiryOptions[0].value,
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
            ].filter(Boolean).join('\n\n'),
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
            throw new Error(serverMessage || (
                response.status === 400
                    ? 'Thông tin gửi lên chưa hợp lệ. Vui lòng kiểm tra lại các trường bắt buộc.'
                    : `Gửi liên hệ thất bại (HTTP ${response.status}). Vui lòng thử lại sau.`
            ))
        }

        const result = await response.json() as { id?: number }
        if (typeof result.id !== 'number' || !Number.isInteger(result.id)) {
            throw new Error('Máy chủ chưa xác nhận mã liên hệ. Vui lòng liên hệ trực tiếp với chúng tôi.')
        }

        submitted.value = true
        submissionId.value = result.id
        form.fullName = ''
        form.companyName = ''
        form.email = ''
        form.phone = ''
        form.inquiryType = inquiryOptions[0].value
        form.message = ''
    } catch (error) {
        errorMessage.value = error instanceof TypeError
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
    <main class="contact-main">
        <ContactBackground/>
        <!-- KHỐI 1: Tách riêng contact-hero__copy -->
        <section class="contact-hero-copy-section" aria-labelledby="contact-page-heading">
            <div class="contact-hero__bg" aria-hidden="true"></div>
            <div class="contact-container">
                <div class="contact-hero__copy">
                    <!-- <span class="contact-eyebrow">{{ t('contact.eyebrow') }}</span> -->
                    <h1 id="contact-page-heading">
                        {{ t('contact.title') }}
                    </h1>
                    <p class="contact-lead">{{ t('contact.lead') }}</p>

                    <ul class="trust-chips" aria-label="Trust signals">
                        <li class="trust-chip">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                stroke-width="2.5" aria-hidden="true">
                                <path d="M20 6 9 17l-5-5" stroke-linecap="round" stroke-linejoin="round" />
                            </svg>
                            HACCP
                        </li>
                        <li class="trust-chip">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                stroke-width="2.5" aria-hidden="true">
                                <path d="M20 6 9 17l-5-5" stroke-linecap="round" stroke-linejoin="round" />
                            </svg>
                            ISO 22000
                        </li>
                        <li class="trust-chip">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                stroke-width="2.5" aria-hidden="true">
                                <path d="M20 6 9 17l-5-5" stroke-linecap="round" stroke-linejoin="round" />
                            </svg>
                            OEM / ODM
                        </li>
                        <li class="trust-chip">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                stroke-width="2.5" aria-hidden="true">
                                <path d="M20 6 9 17l-5-5" stroke-linecap="round" stroke-linejoin="round" />
                            </svg>
                            {{ t('contact.export') }}
                        </li>
                    </ul>

                    <dl class="hero-stats">
                        <div class="hero-stat">
                            <dt>{{ t('contact.feedback') }}</dt>
                            <dd>≤ 24h</dd>
                        </div>
                        <div class="hero-stat">
                            <dt>{{ t('contact.language') }}</dt>
                            <dd>VI / EN</dd>
                        </div>
                        <div class="hero-stat">
                            <dt>MOQ</dt>
                            <dd>{{ t('contact.moq') }}</dd>
                        </div>
                    </dl>
                </div>
            </div>
        </section>

        <!-- KHỐI 2: Tách hẳn riêng phần Form -->
        <section class="contact-form-section" aria-label="Contact inquiry form">
            <div class="contact-container">
                <div class="contact-form-card">
                    <div class="form-card-top">
                        <div class="form-card-heading">
                            <h2>{{ t('contact.formTitle') }}</h2>
                            <span class="form-badge">B2B</span>
                        </div>
                        <p class="form-subtitle">{{ t('contact.formSubtitle') }}</p>
                    </div>

                    <form class="contact-form" @submit.prevent="handleSubmit" novalidate>
                        <div class="form-row">
                            <div class="form-group">
                                <label for="contact-fullname">
                                    {{ t('contact.fullName') }} <span class="required" aria-hidden="true">*</span>
                                </label>
                                <input id="contact-fullname" v-model="form.fullName" type="text"
                                    placeholder="Nguyễn Văn A" maxlength="255" autocomplete="name" required />
                            </div>

                            <div class="form-group">
                                <label for="contact-company">{{ t('contact.companyName') }}</label>
                                <input id="contact-company" v-model="form.companyName" type="text"
                                    placeholder="Công ty TNHH ..." maxlength="255" autocomplete="organization" />
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="contact-email">
                                    {{ t('contact.email') }} <span class="required" aria-hidden="true">*</span>
                                </label>
                                <input id="contact-email" v-model="form.email" type="email"
                                    placeholder="name@company.com" maxlength="190" autocomplete="email" required />
                            </div>

                            <div class="form-group">
                                <label for="contact-phone">
                                    {{ t('contact.phone') }} <span class="required" aria-hidden="true">*</span>
                                </label>
                                <input id="contact-phone" v-model="form.phone" type="tel" placeholder="+84 ..."
                                    maxlength="25" autocomplete="tel" required />
                            </div>
                        </div>

                        <fieldset class="form-group inquiry-fieldset">
                            <legend class="form-legend">{{ t('contact.inquiryType') }}</legend>
                            <div class="inquiry-pills" role="radiogroup" :aria-label="t('contact.inquiryType')">
                                <button v-for="option in inquiryOptions" :key="option.value" type="button" role="radio"
                                    :aria-checked="form.inquiryType === option.value" class="inquiry-pill"
                                    :class="{ 'is-selected': form.inquiryType === option.value }"
                                    @click="form.inquiryType = option.value">
                                    <span class="pill-icon" aria-hidden="true">
                                        <!-- factory -->
                                        <svg v-if="option.icon === 'factory'" width="14" height="14" viewBox="0 0 24 24"
                                            fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M2 20V9l6 3V9l6 3V4l8 5v11H2zM6 20v-4M10 20v-4M14 20v-4M18 20v-4"
                                                stroke-linecap="round" stroke-linejoin="round" />
                                        </svg>

                                        <!-- catalog -->
                                        <svg v-else-if="option.icon === 'catalog'" width="14" height="14"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M4 4h13a2 2 0 0 1 2 2v14H6a2 2 0 0 1-2-2zM4 18a2 2 0 0 1 2-2h13"
                                                stroke-linecap="round" stroke-linejoin="round" />
                                        </svg>
                                        <!-- truck -->
                                        <svg v-else-if="option.icon === 'truck'" width="14" height="14"
                                            viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M1 3h13v13H1zM14 8h4l3 4v4h-7z" stroke-linecap="round"
                                                stroke-linejoin="round" />
                                            <circle cx="5.5" cy="18.5" r="2.5" />
                                            <circle cx="17.5" cy="18.5" r="2.5" />
                                        </svg>
                                        <!-- chat -->
                                        <svg v-else width="14" height="14" viewBox="0 0 24 24" fill="none"
                                            stroke="currentColor" stroke-width="2">
                                            <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"
                                                stroke-linecap="round" stroke-linejoin="round" />
                                        </svg>
                                    </span>
                                    {{ option.label }}
                                </button>
                            </div>
                        </fieldset>

                        <div class="form-group">
                            <label for="contact-message">
                                {{ t('contact.message') }} <span class="required" aria-hidden="true">*</span>
                            </label>
                            <textarea id="contact-message" v-model="form.message" rows="5"
                                placeholder="Mô tả nhu cầu, sản phẩm quan tâm, số lượng dự kiến, thị trường..."
                                required />
                        </div>

                        <Transition name="fade-slide">
                            <p v-if="errorMessage" class="form-feedback error-feedback" role="alert">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2.2" aria-hidden="true">
                                    <circle cx="12" cy="12" r="10" />
                                    <path d="M12 8v4M12 16h.01" stroke-linecap="round" />
                                </svg>
                                {{ errorMessage }}
                            </p>
                        </Transition>

                        <Transition name="fade-slide">
                            <p v-if="submitted" class="form-feedback success-feedback" role="status">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2.5" aria-hidden="true">
                                    <path d="M20 6 9 17l-5-5" stroke-linecap="round" stroke-linejoin="round" />
                                </svg>
                                {{ t('contact.success', { id: submissionId }) }}
                            </p>
                        </Transition>

                        <div class="form-actions">
                            <span class="form-note">
                                <!-- <span class="required" aria-hidden="true">*</span> Required fields -->
                            </span>
                            <button type="submit" class="submit-button" :disabled="submitting">
                                <span class="submit-label">
                                    {{ submitting ? t('contact.sending') : t('contact.send') }}
                                </span>
                                <span v-if="submitting" class="spinner" aria-hidden="true"></span>
                                <svg v-else width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2.2" aria-hidden="true">
                                    <path d="M5 12h14M13 5l7 7-7 7" stroke-linecap="round" stroke-linejoin="round" />
                                </svg>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </section>

        <!-- KHỐI 3: CONTACT DETAILS: info trái nhỏ, map phải lớn -->
        <section class="contact-details" aria-label="Company contact details">
            <div class="contact-container">
                <div class="details-grid">
                    <aside class="contact-info-card">
                        <header class="info-header">
                            <span class="info-eyebrow">{{ t('contact.direct') }}</span>
                            <h2>{{ t('contact.department') }}</h2>
                        </header>

                        <ul class="info-list">
                            <li class="info-item">
                                <span class="info-icon" aria-hidden="true">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" stroke-linecap="round"
                                            stroke-linejoin="round" />
                                        <circle cx="12" cy="10" r="3" />
                                    </svg>
                                </span>
                                <div class="info-body">
                                    <strong>{{ t('contact.factory') }}</strong>
                                    <a href="https://maps.app.goo.gl/G2pHNDFjTDsPnRrZ7" target="_blank" rel="noopener">
                                        Factory Block 1, Lot C1-1/X6-X7, Road D4,<br />
                                        Tan Phu Trung Industrial Park, Cu Chi, HCMC, Vietnam
                                    </a>
                                </div>
                            </li>

                            <li class="info-item">
                                <span class="info-icon" aria-hidden="true">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <path
                                            d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z"
                                            stroke-linecap="round" stroke-linejoin="round" />
                                    </svg>
                                </span>
                                <div class="info-body">
                                    <strong>{{ t('contact.hotline') }}</strong>
                                    <p>
                                        <a href="tel:+84903722771">+(84) 903 722 771</a> · Mrs. Tứ<br />
                                        <a href="tel:+84353960786">+(84) 353 960 786</a> · Mr. Gray
                                    </p>
                                </div>
                            </li>

                            <li class="info-item">
                                <span class="info-icon" aria-hidden="true">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <rect width="20" height="16" x="2" y="4" rx="2" />
                                        <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" stroke-linecap="round"
                                            stroke-linejoin="round" />
                                    </svg>
                                </span>
                                <div class="info-body">
                                    <strong>Email</strong>
                                    <p><a href="mailto:chaugiangfood@gmail.com">chaugiangfood@gmail.com</a></p>
                                </div>
                            </li>
                        </ul>
                    </aside>

                    <div class="map-card">
                        <!-- Badge vị trí phía trên -->
                        <div class="map-card__overlay">
                            <span class="map-pin" aria-hidden="true">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                    stroke-width="2.2">
                                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" stroke-linecap="round"
                                        stroke-linejoin="round" />
                                    <circle cx="12" cy="10" r="3" />
                                </svg>
                            </span>
                            <span>Tan Phu Trung Industrial Park, Cu Chi, HCMC</span>
                        </div>

                        <!-- Bản đồ iframe -->
                        <iframe title="Chau Giang Food Processing Trade Location" loading="lazy"
                            referrerpolicy="no-referrer-when-downgrade" :src="mapSrc" />

                        <!-- Lớp phủ khóa thao tác map & mở Google Maps khi click -->
                        <a :href="googleMapsUrl" target="_blank" rel="noopener noreferrer" class="map-card__click-lock"
                            aria-label="Mở vị trí trong Google Maps"></a>
                    </div>
                </div>
            </div>
        </section>
    </main>
</template>

<style scoped>
.map-card {
    position: relative;
    overflow: hidden;
}

.map-card iframe {
    pointer-events: none;
}

.map-card__overlay {
    position: relative;
    z-index: 3;
}

.map-card__click-lock {
    position: absolute;
    inset: 0;
    z-index: 2;
    cursor: pointer;
}

/* ============ BASE ============ */
.contact-main {
    color: #19332a;
    font-family: inherit;
}

.contact-container {
    width: min(1280px, calc(100% - 40px));
    margin: 0 auto;
}

/* ============ SECTION 1: HERO COPY (TÁCH RIÊNG) ============ */
.contact-hero-copy-section {
    position: relative;
    padding: 4rem 0 2.75rem;
    background: #ffffff;
    overflow: hidden;
}

.contact-hero__bg {
    position: absolute;
    inset: 0;
    pointer-events: none;
}

.contact-hero__bg::before {
    content: '';
    position: absolute;
    inset: 0;
    background-image: radial-gradient(rgba(5, 115, 59, 0.09) 1px, transparent 1px);
    background-size: 22px 22px;
    mask-image: linear-gradient(180deg, rgba(0, 0, 0, 0.45), transparent 70%);
    -webkit-mask-image: linear-gradient(180deg, rgba(0, 0, 0, 0.45), transparent 70%);
}

.contact-hero__copy {
    position: relative;
    z-index: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    text-align: center;
    gap: 1.25rem;
    max-width: 780px;
    margin: 0 auto;
    animation: hero-in 0.7s cubic-bezier(0.22, 1, 0.36, 1) both;
}

.contact-eyebrow {
    align-self: center;
    padding: 0.35rem 0.9rem;
    border-radius: 999px;
    background: rgba(5, 115, 59, 0.10);
    border: 1px solid rgba(5, 115, 59, 0.22);
    color: #05733b;
    font-size: 0.78rem;
    font-weight: 800;
    letter-spacing: 0.12em;
    text-transform: uppercase;
}

.contact-hero__copy h1 {
    margin: 0;
    color: #0b3f24;
    font-size: clamp(2rem, 4vw, 3rem);
    font-weight: 800;
    line-height: 1.15;
    letter-spacing: -0.02em;
}

.contact-lead {
    margin: 0;
    color: #42584c;
    font-size: 1.05rem;
    line-height: 1.7;
    max-width: 620px;
}

/* trust chips */
.trust-chips {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 0.5rem;
    margin: 0.5rem 0 0;
    padding: 0;
    list-style: none;
}

.trust-chip {
    display: inline-flex;
    align-items: center;
    gap: 0.4rem;
    padding: 0.4rem 0.75rem;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.75);
    border: 1px solid #dcead6;
    color: #05733b;
    font-size: 0.82rem;
    font-weight: 700;
    box-shadow: 0 2px 6px rgba(5, 115, 59, 0.05);
    backdrop-filter: blur(6px);
}

.trust-chip svg {
    color: #05733b;
    flex-shrink: 0;
}

/* stats */
.hero-stats {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 0.75rem;
    width: 100%;
    max-width: 460px;
    margin: 1rem auto 0;
    padding: 1rem 0 0;
    border-top: 1px solid rgba(5, 115, 59, 0.12);
    text-align: center;
}

.hero-stat dt {
    margin: 0;
    color: #6b7d72;
    font-size: 0.72rem;
    font-weight: 700;
    letter-spacing: 0.08em;
    text-transform: uppercase;
}

.hero-stat dd {
    margin: 0.15rem 0 0;
    color: #0b3f24;
    font-size: 1.15rem;
    font-weight: 800;
}

/* ============ SECTION 2: FORM (TÁCH HẲN RIÊNG) ============ */
.contact-form-section {
    padding: 0 0 3.5rem;
    background: #ffffff;
}

.contact-form-card {
    position: relative;
    padding: clamp(1.75rem, 3.5vw, 2.5rem);
    border: 1px solid #dcead6;
    border-radius: 22px;
    background: #ffffff;
    box-shadow:
        0 24px 60px rgba(5, 115, 59, 0.12),
        0 6px 14px rgba(5, 115, 59, 0.05);
    animation: card-in 0.7s cubic-bezier(0.22, 1, 0.36, 1) 0.1s both;
}

.contact-form-card::before {
    content: '';
    position: absolute;
    top: -1px;
    left: -1px;
    right: -1px;
    height: 5px;
    border-radius: 22px 22px 0 0;
    background: linear-gradient(90deg, #05733b 0%, #0b8f49 45%, #8cc540 100%);
}

.form-card-top {
    margin-bottom: 1.5rem;
}

.form-card-heading {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1rem;
    margin-bottom: 0.35rem;
}

.contact-form-card h2 {
    margin: 0;
    color: #0b3f24;
    font-size: 1.4rem;
    font-weight: 800;
    letter-spacing: -0.01em;
}

.form-badge {
    display: inline-flex;
    align-items: center;
    padding: 0.25rem 0.65rem;
    border-radius: 6px;
    background: #05733b;
    color: #ffffff;
    font-size: 0.7rem;
    font-weight: 800;
    letter-spacing: 0.1em;
}

.form-subtitle {
    margin: 0;
    color: #5a6c61;
    font-size: 0.92rem;
    line-height: 1.6;
}

.contact-form {
    display: flex;
    flex-direction: column;
    gap: 1.15rem;
}

.form-row {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 1rem;
}

.form-group {
    display: flex;
    flex-direction: column;
    gap: 0.4rem;
    min-width: 0;
}

.form-group label,
.form-legend {
    color: #19332a;
    font-size: 0.85rem;
    font-weight: 700;
    letter-spacing: 0.01em;
}

.form-legend {
    margin: 0;
    padding: 0;
}

.required {
    color: #c93b2b;
    font-weight: 800;
}

.form-group input,
.form-group textarea {
    width: 100%;
    padding: 0.78rem 0.95rem;
    border: 1.5px solid #d5e2d2;
    border-radius: 10px;
    background: #f9fcf8;
    color: #19332a;
    font: inherit;
    font-size: 0.94rem;
    transition: border-color 0.2s ease, box-shadow 0.2s ease, background-color 0.2s ease;
    box-sizing: border-box;
}

.form-group input::placeholder,
.form-group textarea::placeholder {
    color: #8a9b91;
}

.form-group textarea {
    resize: vertical;
    min-height: 120px;
    line-height: 1.6;
}

.form-group input:hover,
.form-group textarea:hover {
    border-color: #b4cba9;
    background: #ffffff;
}

.form-group input:focus,
.form-group textarea:focus {
    outline: none;
    background: #ffffff;
    border-color: #05733b;
    box-shadow: 0 0 0 4px rgba(140, 197, 64, 0.22);
}

/* inquiry */
.inquiry-fieldset {
    border: 0;
    padding: 0;
    margin: 0;
}

.inquiry-pills {
    display: flex;
    flex-wrap: wrap;
    gap: 0.5rem;
    margin-top: 0.45rem;
}

.inquiry-pill {
    display: inline-flex;
    align-items: center;
    gap: 0.4rem;
    padding: 0.5rem 0.85rem;
    border: 1.5px solid #d5e2d2;
    border-radius: 999px;
    background: #f9fcf8;
    color: #3f5247;
    font: inherit;
    font-size: 0.85rem;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.2s ease;
}

.inquiry-pill:hover {
    border-color: #05733b;
    color: #05733b;
    background: #f1f8ee;
}

.inquiry-pill.is-selected {
    border-color: #05733b;
    background: #05733b;
    color: #ffffff;
    box-shadow: 0 6px 16px rgba(5, 115, 59, 0.22);
    transform: translateY(-1px);
}

.pill-icon {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}

/* feedback */
.form-feedback {
    display: flex;
    align-items: flex-start;
    gap: 0.5rem;
    margin: 0;
    padding: 0.8rem 1rem;
    border-radius: 10px;
    font-size: 0.9rem;
    font-weight: 600;
    line-height: 1.5;
}

.form-feedback svg {
    flex-shrink: 0;
    margin-top: 1px;
}

.error-feedback {
    background: #fdf2f1;
    border: 1px solid #f2c7c2;
    color: #a5342b;
}

.success-feedback {
    background: #f1f8ee;
    border: 1px solid #9fd078;
    color: #05733b;
}

/* actions */
.form-actions {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1rem;
    margin-top: 0.4rem;
    padding-top: 1rem;
    border-top: 1px solid #edf4ea;
}

.form-note {
    color: #6b7d72;
    font-size: 0.82rem;
}

.submit-button {
    position: relative;
    overflow: hidden;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 0.55rem;
    min-width: 200px;
    min-height: 48px;
    padding: 0.8rem 1.6rem;
    border: 0;
    border-radius: 11px;
    background: linear-gradient(135deg, #05733b 0%, #0b8f49 65%, #7ab82e 100%);
    color: #ffffff;
    font: inherit;
    font-size: 0.95rem;
    font-weight: 700;
    letter-spacing: 0.01em;
    cursor: pointer;
    box-shadow: 0 10px 22px rgba(5, 115, 59, 0.24);
    transition: transform 0.2s ease, box-shadow 0.2s ease, filter 0.2s ease;
}

.submit-button::after {
    content: '';
    position: absolute;
    top: 0;
    left: -100%;
    width: 100%;
    height: 100%;
    background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.35), transparent);
    transition: left 0.6s ease;
}

.submit-button:hover:not(:disabled)::after {
    left: 100%;
}

.submit-button:hover:not(:disabled) {
    filter: brightness(1.05);
    transform: translateY(-2px);
    box-shadow: 0 14px 28px rgba(5, 115, 59, 0.3);
}

.submit-button:active:not(:disabled) {
    transform: translateY(0);
}

.submit-button:disabled {
    opacity: 0.7;
    cursor: not-allowed;
}

.submit-label {
    position: relative;
    z-index: 1;
}

.spinner {
    width: 16px;
    height: 16px;
    border: 2px solid rgba(255, 255, 255, 0.4);
    border-top-color: #ffffff;
    border-radius: 50%;
    animation: spin 0.7s linear infinite;
}

/* fade-slide transition */
.fade-slide-enter-active,
.fade-slide-leave-active {
    transition: opacity 0.25s ease, transform 0.25s ease;
}

.fade-slide-enter-from,
.fade-slide-leave-to {
    opacity: 0;
    transform: translateY(-4px);
}

/* ============ SECTION 3: DETAILS ============ */
.contact-details {
    padding: 0 0 5rem;
    background: #ffffff;
}

.details-grid {
    display: grid;
    grid-template-columns: minmax(0, 0.85fr) minmax(0, 1.15fr);
    gap: clamp(1.25rem, 3vw, 2rem);
    align-items: stretch;
}

.contact-info-card {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
    text-align: left;
    padding: clamp(1.5rem, 3vw, 2rem);
    border: 1px solid #dcead6;
    border-radius: 20px;
    background: linear-gradient(180deg, #f8fbf6 0%, #eff7eb 100%);
    box-shadow: 0 10px 26px rgba(5, 115, 59, 0.06);
}

.info-header {
    display: flex;
    flex-direction: column;
    gap: 0.35rem;
}

.info-eyebrow {
    color: #05733b;
    font-size: 0.72rem;
    font-weight: 800;
    letter-spacing: 0.12em;
    text-transform: uppercase;
}

.contact-info-card h2 {
    margin: 0;
    color: #0b3f24;
    font-size: 1.2rem;
    font-weight: 800;
    letter-spacing: -0.01em;
}

.info-list {
    margin: 0;
    padding: 0;
    list-style: none;
    display: flex;
    flex-direction: column;
    gap: 1.1rem;
}

.info-item {
    display: flex;
    align-items: flex-start;
    gap: 0.85rem;
}

.info-icon {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 40px;
    height: 40px;
    flex-shrink: 0;
    border-radius: 12px;
    background: #ffffff;
    border: 1px solid #d5e2d2;
    color: #05733b;
    box-shadow: 0 2px 6px rgba(5, 115, 59, 0.06);
    transition: transform 0.25s ease, background-color 0.25s ease;
}

.info-item:hover .info-icon {
    background: #e6f3df;
    transform: rotate(-6deg) scale(1.05);
}

.info-body {
    display: flex;
    flex-direction: column;
    gap: 0.25rem;
    min-width: 0;
}

.info-body strong {
    color: #19332a;
    font-size: 0.85rem;
    font-weight: 800;
    letter-spacing: 0.02em;
    text-transform: uppercase;
}

.info-body p {
    margin: 0;
    color: #42584c;
    font-size: 0.9rem;
    line-height: 1.55;
}

.info-body a {
    color: #05733b;
    font-weight: 600;
    text-decoration: none;
    line-height: 1.55;
    font-size: 0.9rem;
    word-break: break-word;
}

.info-body a:hover {
    text-decoration: underline;
}

/* map */
.map-card {
    position: relative;
    min-height: 440px;
    width: 100%;
    overflow: hidden;
    border: 1px solid #dcead6;
    border-radius: 20px;
    background: #ffffff;
    box-shadow: 0 10px 26px rgba(5, 115, 59, 0.06);
}

.map-card iframe {
    display: block;
    width: 100%;
    height: 100%;
    border: 0;
    min-height: inherit;
}

.map-card__overlay {
    position: absolute;
    top: 14px;
    left: 14px;
    z-index: 2;
    display: inline-flex;
    align-items: center;
    gap: 0.5rem;
    padding: 0.5rem 0.85rem;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.95);
    border: 1px solid #dcead6;
    box-shadow: 0 6px 16px rgba(5, 115, 59, 0.14);
    color: #0b3f24;
    font-size: 0.82rem;
    font-weight: 700;
    max-width: calc(100% - 28px);
}

.map-pin {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 24px;
    height: 24px;
    border-radius: 50%;
    background: #05733b;
    color: #ffffff;
    flex-shrink: 0;
}

/* ============ ANIMATIONS ============ */
@keyframes hero-in {
    from {
        opacity: 0;
        transform: translateY(16px);
    }

    to {
        opacity: 1;
        transform: translateY(0);
    }
}

@keyframes card-in {
    from {
        opacity: 0;
        transform: translateY(20px) scale(0.98);
    }

    to {
        opacity: 1;
        transform: translateY(0) scale(1);
    }
}

@keyframes spin {
    to {
        transform: rotate(360deg);
    }
}

/* ============ RESPONSIVE ============ */
@media (max-width: 960px) {
    .details-grid {
        grid-template-columns: 1fr;
    }

    .map-card {
        min-height: 340px;
    }
}

@media (max-width: 640px) {
    .contact-container {
        width: calc(100% - 28px);
    }

    .contact-hero-copy-section {
        padding: 2.5rem 0 2rem;
    }

    .contact-form-section {
        padding-bottom: 2.5rem;
    }

    .contact-hero__copy h1 {
        font-size: 1.9rem;
    }

    .contact-lead {
        font-size: 0.98rem;
    }

    .form-row {
        grid-template-columns: 1fr;
    }

    .form-actions {
        flex-direction: column-reverse;
        align-items: stretch;
        padding-top: 1.25rem;
    }

    .form-note {
        text-align: center;
        order: 2;
    }

    .submit-button {
        width: 100%;
        order: 1;
        min-height: 50px;
        font-size: 1rem;
    }

    .trust-chips {
        gap: 0.4rem;
    }

    .trust-chip {
        font-size: 0.76rem;
        padding: 0.35rem 0.65rem;
    }

    .hero-stats {
        grid-template-columns: repeat(3, 1fr);
        gap: 0.5rem;
    }

    .hero-stat dd {
        font-size: 1rem;
    }

    .contact-form-card {
        padding: 1.35rem;
    }

    .contact-form-card h2 {
        font-size: 1.2rem;
    }

    .info-item {
        gap: 0.75rem;
    }

    .info-icon {
        width: 36px;
        height: 36px;
    }
}

/* ============ REDUCED MOTION ============ */
@media (prefers-reduced-motion: reduce) {

    .contact-hero__copy,
    .contact-form-card {
        animation: none;
    }

    .submit-button::after {
        display: none;
    }

    .spinner {
        animation: spin 1s linear infinite;
    }

    .fade-slide-enter-active,
    .fade-slide-leave-active,
    .form-group input,
    .form-group textarea,
    .inquiry-pill,
    .submit-button,
    .info-icon {
        transition: none;
    }

    .contact-form-card:hover,
    .submit-button:hover:not(:disabled),
    .submit-button:active:not(:disabled),
    .info-item:hover .info-icon,
    .inquiry-pill.is-selected {
        transform: none;
    }
}
</style>