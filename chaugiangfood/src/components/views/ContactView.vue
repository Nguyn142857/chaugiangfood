<script setup lang="ts">
import { reactive, ref } from 'vue'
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
const errorMessage = ref('')

async function handleSubmit() {
    errorMessage.value = ''
    submitted.value = false

    if (!form.fullName.trim() || !form.email.trim() || !form.message.trim()) {
        errorMessage.value = 'Please fill in your name, email address, and message.'
        return
    }

    submitting.value = true
    try {
        // Gắn API backend khi sẵn sàng, ví dụ:
        // await fetch(`${import.meta.env.VITE_API_BASE_URL || ''}/api/customers`, { method: 'POST', ... })
        await new Promise((resolve) => setTimeout(resolve, 400))

        submitted.value = true
        form.fullName = ''
        form.companyName = ''
        form.email = ''
        form.phone = ''
        form.inquiryType = 'OEM / ODM Private Label'
        form.message = ''
    } catch {
        errorMessage.value = 'Unable to send your inquiry right now. Please try again later.'
    } finally {
        submitting.value = false
    }
}
</script>

<template>
    <section class="contact-page" aria-labelledby="contact-page-heading">
        <div class="contact-container">
            <!-- Header -->
            <header class="contact-header">
                <p class="contact-eyebrow">GET IN TOUCH</p>
                <h1 id="contact-page-heading">Contact Us</h1>
                <p class="contact-lead">
                    Looking for a reliable beverage manufacturer or OEM/ODM private label partner? Reach out to Chau
                    Giang Food
                    Processing Trade Co., Ltd. for product catalogs, samples, and bulk quotations.
                </p>
            </header>

            <!-- Main 2-column grid -->
            <div class="contact-grid">
                <!-- Right: Contact Form -->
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
                                    placeholder="Enter your name" required />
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
                                    placeholder="name@company.com" required />
                            </div>

                            <div class="form-group">
                                <label for="contact-phone">Phone / WhatsApp</label>
                                <input id="contact-phone" v-model="form.phone" type="tel"
                                    placeholder="+1 234 567 890" />
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="contact-inquiry">Inquiry Type</label>
                            <select id="contact-inquiry" v-model="form.inquiryType">
                                <option value="OEM / ODM Private Label">OEM / ODM Private Label</option>
                                <option value="Wholesale & Bulk Distribution">Wholesale &amp; Bulk Distribution</option>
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
                            Thank you! Your inquiry has been received. Our export &amp; sales team will contact you
                            shortly.
                        </p>

                        <div class="form-actions">
                            <button type="submit" class="submit-button" :disabled="submitting">
                                {{ submitting ? 'Sending...' : 'Send Inquiry' }}
                            </button>
                        </div>
                    </form>
                </div>
                <!-- Left: Company Contact Information -->
                <aside class="contact-info-card" aria-label="Company contact details">
                    <div class="map-card">
                <iframe title="Chau Giang Food Processing Trade Location" loading="lazy"
                    referrerpolicy="no-referrer-when-downgrade" :src="mapSrc" />
            </div>
                </aside>

                
            </div>

            <!-- Map Frame -->
            <!-- <div class="map-card">
                <iframe title="Chau Giang Food Processing Trade Location" loading="lazy"
                    referrerpolicy="no-referrer-when-downgrade" :src="mapSrc" />
            </div> -->
        </div>
    </section>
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
    gap: 2rem;
}

.contact-header {
    max-width: 780px;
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

/* Bố cục 2 cột */
.contact-grid {
    display: grid;
    grid-template-columns: minmax(0, 0.9fr) minmax(0, 1.1fr);
    gap: clamp(1.25rem, 3vw, 2rem);
    align-items: stretch;
}

.contact-info-card {
    padding: clamp(1.5rem, 3vw, 2.25rem);
    border: 1px solid #d8e7d3;
    border-radius: 16px;
    background: linear-gradient(180deg, #f8fbf6 0%, #f0f7ec 100%);
    box-shadow: 0 8px 24px rgba(5, 115, 59, 0.06);
}

.contact-info-card h2 {
    margin: 0 0 0.4rem;
    color: #1e3928;
    font-size: 1.35rem;
    font-weight: 700;
    line-height: 1.3;
}

.info-subtitle {
    margin: 0 0 1.5rem;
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
    gap: 1.25rem;
}

.info-item {
    display: flex;
    align-items: flex-start;
    gap: 0.9rem;
}

.info-icon {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 40px;
    height: 40px;
    flex-shrink: 0;
    border-radius: 10px;
    background: #ffffff;
    border: 1px solid #d8e7d3;
    color: #08733c;
}

.info-item strong {
    display: block;
    margin-bottom: 0.2rem;
    color: #1e3928;
    font-size: 0.95rem;
}

.info-item p {
    margin: 0;
    color: #53645a;
    font-size: 0.94rem;
    line-height: 1.6;
}

.info-item a {
    color: #08733c;
    font-weight: 600;
    text-decoration: none;
}

.info-item a:hover {
    text-decoration: underline;
}

/* Cột Form bên phải */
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

/* Khung bản đồ */
.map-card {
    width: 100%;
    height: 360px;
    overflow: hidden;
    border: 1px solid #e4eae3;
    border-radius: 16px;
    box-shadow: 0 8px 24px rgba(27, 66, 39, 0.05);
}

.map-card iframe {
    display: block;
    width: 100%;
    height: 100%;
    border: 0;
}

@media (max-width: 900px) {
    .contact-grid {
        grid-template-columns: 1fr;
    }
}

@media (max-width: 600px) {
    .contact-container {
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