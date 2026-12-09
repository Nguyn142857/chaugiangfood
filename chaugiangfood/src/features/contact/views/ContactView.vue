<script setup lang="ts">
import { reactive, ref } from 'vue'

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const mapSrc = 'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3917.4977238616325!2d106.5376515!3d10.925725199999999!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3174d54f5b284dd9%3A0x8a2b57778172399f!2zQ8O0bmcgdHkgVE5ISCBDaOG6vyBCaeG6v24gTMawxqFuZyBUaOG7sWMgVGjhu7FjIFBo4bqpbSBUaMawxqFuZyBN4bqhaSBDaMOidSBHaWFuZw!5e0!3m2!1svi!2s!4v1796633510320!5m2!1svi!2s'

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
        form.inquiryType = 'OEM / ODM Private Label'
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
        <section class="contact-page" aria-labelledby="contact-page-heading">
            <nav class="breadcrumbs" aria-label="Điều hướng">
                <router-link :to="{ name: 'home' }"><i class="fa-solid fa-house"></i></router-link>
                <span class="breadcrumbs-separator" aria-hidden="true">/</span>
                <span aria-current="page">CONTACT US</span>
            </nav>
            <div class="contact-container">
                <!-- Header -->
                <header class="contact-header">
                    <p class="contact-eyebrow">GET IN TOUCH</p>
                    <h1 id="contact-page-heading">Contact Us</h1>
                    <p class="contact-lead">
                        Looking for a reliable beverage manufacturer or OEM/ODM private label partner? Reach out to Chau
                        Giang Food Processing Trade Co., Ltd. for product catalogs, samples, and bulk quotations.
                    </p>
                </header>

                <!-- Main 2-column grid -->
                <div class="contact-grid">
                    <!-- Left: Contact Form (Chiếm phần lớn diện tích) -->
                    <div class="contact-form-card">
                        <h2>Send Us a Message</h2>
                        <p class="form-subtitle">
                            Tell us about your target market, packaging format, or estimated order volume.
                        </p>

                        <form class="contact-form" @submit.prevent="handleSubmit" novalidate>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="contact-fullname">Full Name <span class="required">*</span></label>
                                    <input id="contact-fullname" v-model="form.fullName" type="text"
                                        placeholder="Enter your name" maxlength="255" autocomplete="name" required />
                                </div>

                                <div class="form-group">
                                    <label for="contact-company">Company / Brand Name</label>
                                    <input id="contact-company" v-model="form.companyName" type="text"
                                        placeholder="Enter your company name" />
                                </div>
                            </div>

                            <div class="form-row">
                                <div class="form-group">
                                    <label for="contact-email">Email Address <span class="required">*</span></label>
                                    <input id="contact-email" v-model="form.email" type="email"
                                        placeholder="name@company.com" maxlength="190" autocomplete="email" required />
                                </div>

                                <div class="form-group">
                                    <label for="contact-phone">Phone / WhatsApp <span class="required">*</span></label>
                                    <input id="contact-phone" v-model="form.phone" type="tel"
                                        placeholder="+1 234 567 890" maxlength="25" autocomplete="tel" required />
                                </div>
                            </div>

                            <div class="form-group">
                                <label for="contact-inquiry">Inquiry Type</label>
                                <select id="contact-inquiry" v-model="form.inquiryType">
                                    <option value="OEM / ODM Private Label">OEM / ODM Private Label</option>
                                    <option value="Wholesale & Bulk Distribution">Wholesale &amp; Bulk Distribution
                                    </option>
                                    <option value="Product Catalog & Samples">Product Catalog &amp; Samples</option>
                                    <option value="Other Inquiry">Other Inquiry</option>
                                </select>
                            </div>

                            <div class="form-group">
                                <label for="contact-message">Message <span class="required">*</span></label>
                                <textarea id="contact-message" v-model="form.message" rows="5"
                                    placeholder="Write your inquiry details here..." required />
                            </div>

                            <p v-if="errorMessage" class="form-feedback error-feedback" role="alert">
                                {{ errorMessage }}
                            </p>
                            <p v-if="submitted" class="form-feedback success-feedback" role="status">
                                Đã gửi thành công. Mã liên hệ của bạn là #{{ submissionId }}. Bộ phận kinh doanh sẽ sớm
                                liên hệ.
                            </p>

                            <div class="form-actions">
                                <button type="submit" class="submit-button" :disabled="submitting">
                                    {{ submitting ? 'Sending...' : 'Send Inquiry' }}
                                </button>
                            </div>
                        </form>
                    </div>

                </div>

                <section class="contact-details" aria-label="Company contact details">
                    <aside class="contact-info-card">
                        <h2>Direct Contact</h2>
                        <p class="info-subtitle">Export &amp; OEM/ODM Sales Department</p>

                        <ul class="info-list">
                            <li class="info-item">
                                <span class="info-icon" aria-hidden="true">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" />
                                        <circle cx="12" cy="10" r="3" />
                                    </svg>
                                </span>
                                <div>
                                    <strong>Factory &amp; Office</strong>
                                    <p>Factory Block 1, Lot C1-1/X6-X7, Road D4, Tan Phu Trung Industrial Park, Cu Chi,
                                        HCMC, Vietnam</p>
                                </div>
                            </li>

                            <li class="info-item">
                                <span class="info-icon" aria-hidden="true">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <path
                                            d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z" />
                                    </svg>
                                </span>
                                <div>
                                    <strong>Hotline / WhatsApp</strong>
                                    <p>
                                        <a href="tel:+84903722771">+(84) 903 722 771</a> (Mrs. Tứ)<br />
                                        <a href="tel:+84353960786">+(84) 353 960 786</a> (Mr. Gray)
                                    </p>
                                </div>
                            </li>

                            <li class="info-item">
                                <span class="info-icon" aria-hidden="true">
                                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                        stroke-width="2">
                                        <rect width="20" height="16" x="2" y="4" rx="2" />
                                        <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" />
                                    </svg>
                                </span>
                                <div>
                                    <strong>Email</strong>
                                    <p><a href="mailto:chaugiangfood@gmail.com">chaugiangfood@gmail.com</a></p>
                                </div>
                            </li>
                        </ul>
                    </aside>

                    <div class="map-card">
                        <iframe title="Chau Giang Food Processing Trade Location" loading="lazy"
                            referrerpolicy="no-referrer-when-downgrade" :src="mapSrc" />
                    </div>
                </section>

                <!-- <nav class="contact-bottom-nav" aria-label="Điều hướng trang liên hệ">
                <router-link :to="{ name: 'home' }">HOME</router-link>
                <span class="contact-nav-separator" aria-hidden="true">/</span>
                <span aria-current="page">CONTACT US</span>
            </nav> -->
            </div>
        </section>
    </main> 
</template>

<style scoped>
.contact-page {
    min-height: 70vh;
    padding: 2.5rem 0 4rem;
    color: #23332a;
}

.contact-container {
    width: min(1400px, calc(100% - 40px));
    margin: 0 auto;
    display: flex;
    flex-direction: column;
    gap: 2.25rem;
}

.breadcrumbs {
    width: min(1400px, calc(100% - 40px));
    min-height: 44px;
    margin: 0 auto 0.5rem;
    display: flex;
    align-items: center;
    gap: 0.55rem;
    color: #08733c;
    font-size: 0.82rem;
    font-weight: 700;
    letter-spacing: 0.1em;
}

.breadcrumbs a {
    color: #53645a;
    text-decoration: none;
}

.breadcrumbs a:hover {
    color: #08733c;
    text-decoration: underline;
}

.breadcrumbs-separator {
    color: #a7b3a9;
}

.contact-header {
    max-width: 760px;
    margin: 0 auto;
    text-align: center;
}

.contact-eyebrow {
    margin: 0 0 0.35rem;
    color: #08733c;
    font-size: 0.85rem;
    font-weight: 700;
    letter-spacing: 0.12em;
    text-transform: uppercase;
}

.contact-header h1 {
    margin: 0 0 0.65rem;
    color: #1e3928;
    font-size: clamp(1.85rem, 3.5vw, 2.6rem);
    font-weight: 700;
    line-height: 1.2;
}

.contact-lead {
    margin: 0;
    color: #53645a;
    font-size: 1.02rem;
    line-height: 1.7;
}

.contact-grid {
    width: min(900px, 100%);
    margin: 0 auto;
}

.contact-form-card {
    padding: clamp(1.5rem, 3vw, 2.25rem);
    border: 1px solid #e4eae3;
    border-radius: 16px;
    background: #ffffff;
    box-shadow: 0 8px 24px rgba(27, 66, 39, 0.06);
}

.contact-form-card h2 {
    margin: 0 0 0.35rem;
    color: #1e3928;
    font-size: 1.35rem;
    font-weight: 700;
}

.form-subtitle {
    margin: 0 0 1.4rem;
    color: #627268;
    font-size: 0.94rem;
}

.contact-form {
    display: flex;
    flex-direction: column;
    gap: 1rem;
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
    text-align: left;
}

.form-group label {
    color: #1e3928;
    font-size: 0.9rem;
    font-weight: 600;
}

.required {
    color: #c93b2b;
}

.form-group input,
.form-group select,
.form-group textarea {
    width: 100%;
    padding: 0.72rem 0.9rem;
    border: 1px solid #cfd9ce;
    border-radius: 10px;
    background: #ffffff;
    color: #1e3928;
    font: inherit;
    font-size: 0.95rem;
    transition: border-color 0.2s ease, box-shadow 0.2s ease;
}

.form-group textarea {
    resize: vertical;
    min-height: 120px;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
    outline: none;
    border-color: #8cc540;
    box-shadow: 0 0 0 3px rgba(140, 197, 64, 0.22);
}

.form-feedback {
    margin: 0;
    padding: 0.75rem 1rem;
    border-radius: 10px;
    font-size: 0.92rem;
    font-weight: 500;
}

.error-feedback {
    background: #fdf2f1;
    border: 1px solid #f2c7c2;
    color: #a5342b;
}

.success-feedback {
    background: #f1f8ee;
    border: 1px solid #c7e2be;
    color: #08733c;
}

.form-actions {
    margin-top: 0.25rem;
}

.submit-button {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    min-width: 170px;
    min-height: 46px;
    padding: 0.7rem 1.5rem;
    border: 0;
    border-radius: 9999px;
    background: linear-gradient(135deg, #8cc540 0%, #08733c 100%);
    color: #ffffff;
    font: inherit;
    font-size: 0.98rem;
    font-weight: 600;
    cursor: pointer;
    transition: transform 0.18s ease, filter 0.18s ease;
}

.submit-button:hover:not(:disabled) {
    filter: brightness(1.05);
    transform: translateY(-1px);
}

.submit-button:disabled {
    opacity: 0.7;
    cursor: not-allowed;
}

.contact-bottom-nav {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 0.75rem;
    min-height: 52px;
    width: 100%;
    border-top: 1px solid #dfe8dc;
    border-bottom: 1px solid #dfe8dc;
    color: #08733c;
    font-size: 0.82rem;
    font-weight: 700;
    letter-spacing: 0.1em;
}

.contact-bottom-nav a {
    color: #53645a;
    text-decoration: none;
    transition: color 0.2s ease;
}

.contact-bottom-nav a:hover {
    color: #08733c;
}

.contact-nav-separator {
    color: #a7b3a9;
}

.contact-details {
    display: grid;
    grid-template-columns: minmax(0, 0.85fr) minmax(0, 1.15fr);
    gap: clamp(1.25rem, 3vw, 2rem);
}

.contact-info-card {
    display: flex;
    flex-direction: column;
    gap: 1.5rem;
    padding: clamp(1.5rem, 3vw, 2.25rem);
    border: 1px solid #d8e7d3;
    border-radius: 16px;
    background: linear-gradient(180deg, #f8fbf6 0%, #f0f7ec 100%);
    box-shadow: 0 8px 24px rgba(5, 115, 59, 0.06);
}

.contact-info-card h2 {
    margin: 0 0 0.35rem;
    color: #1e3928;
    font-size: 1.35rem;
    font-weight: 700;
}

.info-subtitle {
    margin: 0 0 1.25rem;
    color: #08733c;
    font-size: 0.92rem;
    font-weight: 600;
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
    width: 38px;
    height: 38px;
    flex-shrink: 0;
    border-radius: 10px;
    background: #ffffff;
    border: 1px solid #d8e7d3;
    color: #08733c;
}

.info-item strong {
    display: block;
    margin-bottom: 0.15rem;
    color: #1e3928;
    font-size: 0.92rem;
}

.info-item p {
    margin: 0;
    color: #53645a;
    font-size: 0.9rem;
    line-height: 1.55;
}

.info-item a {
    color: #08733c;
    font-weight: 600;
    text-decoration: none;
}

.info-item a:hover {
    text-decoration: underline;
}

/* Map tự động giãn đầy khoảng trống còn lại */
.map-card {
    min-height: 360px;
    width: 100%;
    overflow: hidden;
    border: 1px solid #d8e7d3;
    border-radius: 12px;
    background: #ffffff;
}

.map-card iframe {
    display: block;
    width: 100%;
    height: 100%;
    border: 0;
}

@media (max-width: 900px) {
    .contact-details {
        grid-template-columns: 1fr;
    }

    .map-card {
        min-height: 280px;
    }
}

@media (max-width: 600px) {
    .contact-container {
        width: calc(100% - 28px);
    }

    .breadcrumbs {
        width: calc(100% - 28px);
    }

    .form-row {
        grid-template-columns: 1fr;
    }

    .submit-button {
        width: 100%;
    }
}
</style>