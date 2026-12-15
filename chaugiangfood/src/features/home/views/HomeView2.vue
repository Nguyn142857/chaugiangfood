<script setup lang="ts">
import { computed, onMounted, onUnmounted, reactive, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import aboutImage1 from '../../../assets/social image - square/aboutushome1.jpg'
import aboutImage2 from '../../../assets/social image - square/aboutushome2.jpg'
import aboutImage3 from '../../../assets/social image - square/aboutushome3.jpg'
import aboutImage4 from '../../../assets/social image - square/aboutushome4.jpg'
import contactBackground from '../../../assets/social image - square/Artboard 1-100.jpg'
import directorImage from '../../../assets/social image - square/cô Tứ.jpg'
import SlideBanner from '../components/Slidesbanner.vue'

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const { locale, t } = useI18n()

interface CategoryItem {
  id: number
  name: string
  nameEn: string | null
  imageUrl: string | null
  sortOrder: number | null
}

function isCategoryItem(value: unknown): value is CategoryItem {
  if (typeof value !== 'object' || value === null) return false
  return 'id' in value
    && typeof value.id === 'number'
    && 'name' in value
    && typeof value.name === 'string'
    && 'nameEn' in value
    && (typeof value.nameEn === 'string' || value.nameEn === null)
    && 'imageUrl' in value
    && (typeof value.imageUrl === 'string' || value.imageUrl === null)
    && 'sortOrder' in value
    && (typeof value.sortOrder === 'number' || value.sortOrder === null)
}

function resolveCategoryImageUrl(url: string | null) {
  if (!url?.trim()) return null
  const imageUrl = url.trim()
  if (/^https?:\/\//i.test(imageUrl)) return imageUrl

  const normalizedUrl = imageUrl.startsWith('uploads/') ? `/${imageUrl}` : imageUrl
  return normalizedUrl.startsWith('/uploads/')
    ? `${apiBaseUrl}${normalizedUrl}`
    : normalizedUrl
}

const categoryItems = ref<CategoryItem[]>([])
const categoryLoading = ref(false)
const categoryError = ref('')
const failedCategoryImageIds = ref<number[]>([])
let categoryController: AbortController | null = null

async function loadCategoryItems() {
  categoryController?.abort()
  const controller = new AbortController()
  categoryController = controller
  categoryLoading.value = true
  categoryError.value = ''

  try {
    const response = await fetch(`${apiBaseUrl}/api/categories`, { signal: controller.signal })
    if (!response.ok) {
      throw new Error(`Không thể tải danh mục sản phẩm (HTTP ${response.status}).`)
    }

    const result: unknown = await response.json()
    if (!Array.isArray(result) || !result.every(isCategoryItem)) {
      throw new Error('Dữ liệu danh mục sản phẩm không hợp lệ.')
    }

    categoryItems.value = result
      .sort((first, second) => (first.sortOrder ?? 0) - (second.sortOrder ?? 0))
      .slice(0, 12)
      .map((category) => ({
        ...category,
        imageUrl: resolveCategoryImageUrl(category.imageUrl)
      }))
    failedCategoryImageIds.value = []
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    categoryError.value = requestError instanceof Error
      ? requestError.message
      : 'Đã xảy ra lỗi khi tải danh mục sản phẩm.'
  } finally {
    if (categoryController === controller) categoryLoading.value = false
  }
}

function handleCategoryImageError(categoryId: number) {
  if (!failedCategoryImageIds.value.includes(categoryId)) {
    failedCategoryImageIds.value.push(categoryId)
  }
}

onMounted(() => {
  void loadCategoryItems()
})

onUnmounted(() => {
  categoryController?.abort()
})

const stats = computed(() => [
  { value: '36+', label: t('home.experience') },
  { value: '4+', label: t('home.factories') },
  { value: '50+', label: t('home.markets') },
  { value: '100+', label: t('home.brands') }
])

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
      sourcePage: '/'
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
  <main class="home-page">
    <SlideBanner />

    <section class="intro-strip" :aria-label="t('home.highlights')">
      <div class="container">
        <div class="intro-grid">
          <div class="intro-copy">

            <h1>{{ t('home.title') }}</h1>
            <!-- <span class="eyebrow">{{ t('home.eyebrow') }}</span>
            <p>
              {{ t('home.intro') }}
            </p>

            <div class="stats-grid">
              <article v-for="stat in stats" :key="stat.label" class="stat-card">
                <strong>{{ stat.value }}</strong>
                <span>{{ stat.label }}</span>
              </article>
            </div>

            <div class="intro-actions">
              <a href="#featured-products" class="primary-button">{{ t('home.explore') }}</a>
              <a href="#contact-section" class="text-link">{{ t('home.inquiry') }} <span>→</span></a>
            </div> -->
          </div>
        </div>
      </div>
    </section>

    <section id="featured-products" class="products-section section-padding">
      <div class="container">
        <div class="section-heading">
          <div>
            <!-- <span class="eyebrow">{{ t('home.ourProducts') }}</span>
            <h2>{{ t('home.flavors') }}</h2> -->
          </div>
        </div>

        <p v-if="categoryLoading" class="category-load-state" role="status">
          Đang tải danh mục sản phẩm...
        </p>
        <p v-else-if="categoryError" class="category-load-state category-load-state--error" role="alert">
          {{ categoryError }}
          <button type="button" @click="loadCategoryItems">Thử lại</button>
        </p>
        <p v-else-if="categoryItems.length === 0" class="category-load-state" role="status">
          Chưa có danh mục sản phẩm.
        </p>

        <div v-else class="category-grid">
          <article v-for="category in categoryItems" :key="category.id" class="category-card">
            <img
              v-if="category.imageUrl && !failedCategoryImageIds.includes(category.id)"
              :src="category.imageUrl"
              :alt="locale === 'en' && category.nameEn ? category.nameEn : category.name"
              loading="lazy"
              @error="handleCategoryImageError(category.id)"
            />
            <div v-else class="category-image-placeholder" aria-hidden="true">CG FOOD</div>
            <div class="category-overlay">
              <h3>{{ locale === 'en' && category.nameEn ? category.nameEn : category.name }}</h3>
            </div>
          </article>
        </div>
      </div>
    </section>

    <section class="about-section section-padding">
      <div class="container">
        <div class="about-grid">
          <div class="about-gallery">
            <div class="gallery-col">
              <img :src="aboutImage2" alt="Chau Giang beverage products" class="ratio-3-4" />
              <img :src="aboutImage1" alt="Chau Giang production" class="ratio-4-3" />
            </div>

            <div class="gallery-col">
              <img :src="aboutImage3" alt="Chau Giang factory" class="ratio-4-3" />
              <img :src="aboutImage4" alt="Chau Giang team" class="ratio-3-4" />
            </div>
          </div>

          <div class="about-copy">
            <span class="eyebrow light">{{ t('home.about') }}</span>
            <h2>{{ t('home.companyname') }}</h2>
            <p>
              {{ t('home.aboutP1') }}
            </p>
            <p>
              {{ t('home.aboutP2') }}
            </p>

            <!-- <div class="feature-list">
              <span>{{ t('home.filling') }}</span>
              <span>{{ t('home.packaging') }}</span>
              <span>{{ t('home.standards') }}</span>
            </div>

            <a href="/company-profile" class="text-link light-link">{{ t('home.discover') }} <span>→</span></a> -->
          </div>
        </div>
      </div>

      <div class="container">
        <div class="director-card">
          <div class="director-copy">
            <h2>Mrs. Le Thi Tu</h2>
            <p class="director-role">{{ t('home.founder') }}</p>
            <p>{{ t('about.founderP1') }}</p>
            <p>{{ t('about.founderP2') }}</p>
            <p>{{ t('about.founderP3') }}</p>
          </div>

          <div class="director-media">
            <img :src="directorImage" alt="Mrs. Le Thi Tu" />
          </div>
        </div>
      </div>
    </section>

    <section class="founder-quote-section">
      <div class="container">
        <figure class="founder-quote-box">
          <blockquote class="founder-quote">
            {{ t('home.founderQuote') }}
          </blockquote>
        </figure>
      </div>
    </section>

    <section class="director-section section-padding">
      <div class="container">
        <div class="video-card">
          <iframe src="https://www.youtube.com/embed/lYsEiGUrlJY?rel=0" title="Chau Giang Food Company Profile"
            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
            allowfullscreen></iframe>
        </div>
      </div>
    </section>

    <section id="contact-section" class="contact-section section-padding">
      <div class="contact-background" :style="{ backgroundImage: `url(${contactBackground})` }"></div>
      <div class="container contact-container">
        <div class="contact-copy">
          <span class="eyebrow light">{{ t('home.work') }}</span>
          <h2>{{ t('home.idea') }}</h2>
          <p>
            {{ t('home.ideaText') }}
          </p>
        </div>

        <form class="contact-form" @submit.prevent="handleSubmit" novalidate>
          <div class="form-row">
            <label for="home-contact-fullname">
              <span>{{ t('contact.fullName') }} <strong class="required">*</strong></span>
              <input id="home-contact-fullname" v-model="form.fullName" type="text" placeholder="Enter your name"
                maxlength="255" autocomplete="name" required />
            </label>

            <label for="home-contact-company">
              <span>{{ t('contact.companyName') }}</span>
              <input id="home-contact-company" v-model="form.companyName" type="text"
                placeholder="Enter your company name" />
            </label>
          </div>

          <div class="form-row">
            <label for="home-contact-email">
              <span>{{ t('contact.email') }} <strong class="required">*</strong></span>
              <input id="home-contact-email" v-model="form.email" type="email" placeholder="name@company.com"
                maxlength="190" autocomplete="email" required />
            </label>

            <label for="home-contact-phone">
              <span>{{ t('contact.phone') }} <strong class="required">*</strong></span>
              <input id="home-contact-phone" v-model="form.phone" type="tel" placeholder="+1 234 567 890" maxlength="25"
                autocomplete="tel" required />
            </label>
          </div>

          <label for="home-contact-inquiry">
            <span>{{ t('contact.inquiryType') }}</span>
            <select id="home-contact-inquiry" v-model="form.inquiryType">
              <option value="OEM / ODM Private Label">OEM / ODM Private Label</option>
              <option value="Wholesale & Bulk Distribution">Wholesale &amp; Bulk Distribution</option>
              <option value="Product Catalog & Samples">Product Catalog &amp; Samples</option>
              <option value="Other Inquiry">Other Inquiry</option>
            </select>
          </label>

          <label for="home-contact-message">
            <span>{{ t('contact.message') }} <strong class="required">*</strong></span>
            <textarea id="home-contact-message" v-model="form.message" rows="5" placeholder="Tell us about your project"
              required></textarea>
          </label>

          <p v-if="errorMessage" class="form-feedback error-feedback" role="alert">
            {{ errorMessage }}
          </p>
          <p v-if="submitted" class="form-feedback success-feedback" role="status">
            {{ t('contact.success', { id: submissionId }) }}
          </p>

          <button type="submit" :disabled="submitting">
            {{ submitting ? t('contact.sending') : t('contact.send') }}
          </button>
        </form>
      </div>
    </section>
  </main>
</template>

<style scoped>
.home-page {
  --green: #05733b;
  --lime: #8cc540;
  --lime-dark: #74ae28;
  --lime-soft: #b7ea6c;
  --ink: #173225;
  --body-copy: #000000;
  --muted: #587063;
  --paper: #fff;
  background: #ffffff;
}

.home-page :deep(.container) {
  max-width: 1440px;
}

.section-padding {
  padding: 24px 0;
  justify-content: center;
}

.eyebrow {
  display: inline-block;
  font-size: 1.25rem;
  font-weight: 800;
  letter-spacing: 0.16em;
  text-transform: uppercase;
}

.intro-strip {
  position: relative;
  z-index: 2;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 64px 0;
  background: #ffffff;
}

.intro-strip .container {
  width: 100%;
  margin-inline: auto;
}

.intro-grid {
  display: flex;
  align-items: center;
  justify-content: center;
}

.intro-copy {
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
}

.intro-copy h1 {
  max-width: 1440px;
  margin: 0;
  color: var(--lime);
  font-size: 64px;
  font-weight: 500;
  line-height: 1.12;
  letter-spacing: -0.035em;
  text-align: center;
}

.intro-copy p {
  max-width: 720px;
  margin-inline: auto;
  color: var(--body-copy);
  font-size: 1.08rem;
  line-height: 1.75;
}

.stats-grid {
  justify-content: center;
  width: 100%;
  max-width: 1080px;
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 16px;
  margin: 32px auto 0;
}

.stat-card {
  min-height: 132px;
  padding: 22px 24px;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  border-radius: 18px;
}

.stat-card strong {
  font-size: clamp(2rem, 4vw, 3.3rem);
  line-height: 1;
}

.stat-card span {
  font-weight: 700;
}

.intro-actions {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 24px;
  margin-top: 32px;
}

.primary-button {
  padding: 14px 22px;
  border-radius: 999px;
  color: #ffffff;
  background: var(--green);
  font-weight: 700;
  text-decoration: none;
  transition: transform 0.2s ease, background-color 0.2s ease;
}

.primary-button:hover {
  color: #ffffff;
  background: #045d31;
  transform: translateY(-2px);
}

.text-link {
  color: var(--green);
  font-weight: 800;
  text-decoration: none;
}

.text-link:hover {
  color: var(--lime-dark);
}

.text-link.light-link {
  color: var(--green);
}

.text-link.light-link:hover {
  color: var(--lime-dark);
}

.text-link span {
  display: inline-block;
  color: var(--lime);
  transition: transform 0.2s ease;
}

.text-link:hover span {
  transform: translateX(5px);
}

.products-section {
  background: var(--paper);
}

.products-section.section-padding {
  padding-top: 0;
}

.products-section .section-heading {
  display: none;
}

.section-heading {
  display: grid;
  grid-template-columns: 1fr;
  gap: 12px;
  margin-bottom: 36px;
}

.section-heading h2 {
  margin: 12px 0 0;
  color: var(--green);
  font-size: clamp(2.2rem, 4vw, 3.8rem);
  font-weight: 800;
  line-height: 1.12;
  letter-spacing: -0.035em;
}

.category-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 22px;
}

.category-load-state {
  margin: 0;
  color: var(--muted);
  text-align: center;
}

.category-load-state--error {
  color: #a52c2c;
}

.category-load-state button {
  margin-left: 8px;
  padding: 4px 10px;
  border: 1px solid currentColor;
  border-radius: 999px;
  background: transparent;
  color: inherit;
  font: inherit;
  font-weight: 700;
  cursor: pointer;
}

.category-card {
  position: relative;
  aspect-ratio: 1 / 1;
  overflow: hidden;
  border: 1px solid #dbe8db;
  border-radius: 20px;
  background: #edf3e9;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.category-card:hover {
  transform: translateY(-6px);
  box-shadow: 0 18px 36px rgba(5, 115, 59, 0.12);
}

.category-card img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.45s ease;
}

.category-image-placeholder {
  display: grid;
  width: 100%;
  height: 100%;
  place-items: center;
  background: linear-gradient(145deg, #f3f8ed, #e1efda);
  color: var(--green);
  font-size: 1.1rem;
  font-weight: 800;
  letter-spacing: 0.16em;
}

.category-card:hover img {
  transform: scale(1.06);
}

.category-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: flex-end;
  padding: 22px;
  color: #ffffff;
  background: linear-gradient(to top, rgba(7, 52, 30, 0.88), rgba(7, 52, 30, 0) 72%);
  opacity: 0;
  text-align: center;
  transform: translateY(12px);
  transition: opacity 0.3s ease, transform 0.3s ease;
}

.category-card:hover .category-overlay {
  opacity: 1;
  transform: translateY(0);
}

.category-overlay h3 {
  margin: 0;
  color: #ffffff;
  font-size: 1.2rem;
  font-weight: 800;
  line-height: 1.25;
}

.about-section {
  background: #ffffff;
}

.about-section.section-padding {
  padding-bottom: 24px;
}

.director-section.section-padding {
  padding-top: 24px;
  max-width: 1440px;
  width: 100%;
  margin-inline: auto;
}

.about-grid {
  display: grid;
  grid-template-columns: minmax(0, 40%) minmax(0, 1fr);
  gap: 56px;
  align-items: stretch;
}

.about-gallery {
  width: 100%;
  min-width: 0;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 14px;
  align-items: start;
  align-content: start;
  justify-self: stretch;
}

.gallery-col {
  width: 100%;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.gallery-col img {
  width: 100%;
  height: auto;
  display: block;
  border-radius: 18px;
  object-fit: cover;
}

.ratio-3-4 {
  aspect-ratio: 3 / 4;
}

.ratio-4-3 {
  aspect-ratio: 4 / 3;
}

.about-copy {
  height: 100%;
  display: flex;
  flex-direction: column;
  justify-content: left;
  align-items: flex-start;
  text-align: left;
  padding: clamp(36px, 6vw, 72px) clamp(36px, 6vw, 72px) clamp(36px, 6vw, 72px) 0;
  border-radius: 28px;
  color: var(--body-copy);
}

.about-copy h2 {
  margin: 12px 0 20px;
  color: var(--green);
  font-size: clamp(2.2rem, 4vw, 3.8rem);
  line-height: 1.12;
  letter-spacing: -0.035em;
}

.about-copy p {
  width: 100%;
  max-width: 700px;
  margin: 0 0 16px;
  color: var(--body-copy);
  font-size: 1.08rem;
  font-weight: 400;
  line-height: 1.75;
}

.feature-list {
  justify-content: flex-start;
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  margin: 28px 0;
}

.feature-list span {
  padding: 9px 13px;
  border-radius: 999px;
  color: var(--green);
  background: #ffffff;
  border: 1px solid rgba(5, 115, 59, 0.25);
  font-size: 0.82rem;
  font-weight: 800;
}

.video-card {
  width: 100%;
  aspect-ratio: 16 / 9;
  overflow: hidden;
  border-radius: 24px;
  margin: 12px auto 0;
  background: #dfeadd;
  box-shadow: 0 20px 50px rgba(23, 50, 37, 0.12);
}

.video-card iframe {
  width: 100%;
  height: 100%;
  border: 0;
}

.director-card {
  min-height: 620px;
  margin-top: 12px;
  display: grid;
  grid-template-columns: minmax(0, 1.35fr) minmax(0, 0.75fr);
  gap: 36px;
  align-items: stretch;
}

.director-copy {
  height: 100%;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-end;
  text-align: right;
  padding: clamp(28px, 4vw, 48px);
  border-radius: 28px;
  background: rgba(140, 197, 64, 0.3);
  border: 1px solid #cce3d3;
  color: var(--body-copy);
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.08);
}

.director-copy h2 {
  margin: 0 0 6px;
  color: var(--green);
  font-family: var(--font-sans);
  font-size: clamp(2.2rem, 3.6vw, 3.4rem);
  font-weight: 800;
  line-height: 1.12;
  letter-spacing: -0.035em;
}

.director-copy .director-role {
  width: 100%;
  max-width: 100%;
  margin: 0 0 22px;
  color: var(--green);
  font-family: var(--font-sans);
  font-size: clamp(1rem, 1.25vw, 1.2rem);
  font-style: italic;
  font-weight: 600;
  line-height: 1.4;
  text-align: right;
}

.director-copy p {
  width: 100%;
  max-width: 100%;
  margin: 0 0 18px;
  color: var(--body-copy);
  font-family: var(--font-sans);
  font-size: clamp(1.05rem, 1.45vw, 1.4rem);
  font-weight: 500;
  line-height: 1.55;
  text-align: right;
}

.director-copy p:last-child {
  margin-bottom: 0;
}

.director-media {
  width: 100%;
  height: 100%;
  min-height: 440px;
  overflow: hidden;
  border-radius: 28px;
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.12);
}

.director-media img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center top;
  display: block;
}

.contact-section {
  position: relative;
  overflow: hidden;
  min-height: 1260px;
  display: flex;
  align-items: flex-start;
  padding-top: 48px;
  padding-bottom: 96px;
  background: transparent;
  border-radius: 40px;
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

.contact-copy h2 {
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

.founder-quote-section {
  margin-top: 10px;
  padding: 28px 0 12px;
}

.founder-quote-box {
  position: relative;
  isolation: isolate;
  width: min(100%, 1100px);
  margin: 10px auto;
  padding: clamp(20px, 3vw, 36px) clamp(20px, 4vw, 48px);
  border-radius: 24px;
  overflow: hidden;
  text-align: center;
}

.founder-quote {
  position: relative;
  z-index: 1;
  margin: 0;
  padding: 0;
  border: 0;
  color: #05733b;
  font-family: 'Fz Poppins', sans-serif;
  font-size: 36px;
  font-style: italic;
  font-weight: 600;
  line-height: 100%;
  letter-spacing: 0;
  text-align: center;
}

.founder-quote::before {
  position: absolute;
  z-index: -1;
  top: -0.5em;
  left: 0.16em;
  color: rgba(255, 255, 255, 0.16);
  content: '“';
  font-size: clamp(9rem, 20vw, 18rem);
  font-style: normal;
  font-weight: 800;
  line-height: 1;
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

@media (max-width: 991.98px) {
  .section-padding {
    padding: 72px 0;
  }

  .section-heading,
  .about-grid,
  .director-card,
  .contact-container {
    grid-template-columns: 1fr;
  }

  .about-grid,
  .contact-container {
    gap: 40px;
  }

  .about-copy {
    height: auto;
  }

  .director-card {
    min-height: 0;
    margin-top: 48px;
    grid-template-columns: 1fr;
    gap: 24px;
  }

  .director-copy {
    height: auto;
    align-items: flex-start;
    text-align: left;
  }

  .director-copy .director-role,
  .director-copy p {
    max-width: 100%;
    text-align: left;
  }

  .director-media {
    min-height: 0;
    max-width: 360px;
    aspect-ratio: 3 / 4;
  }

  .stats-grid,
  .form-row {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .category-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .contact-copy {
    padding-top: 0;
  }
}

@media (max-width: 575.98px) {
  .section-padding {
    padding: 56px 0;
  }

  .founder-quote-section {
    margin-top: 24px;
  }

  .intro-strip {
    padding: 24px 0;
  }

  .products-section.section-padding {
    padding-top: 0;
  }

  .stats-grid,
  .form-row {
    grid-template-columns: 1fr;
  }

  .intro-actions {
    align-items: flex-start;
    flex-direction: column;
  }

  .category-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 12px;
  }

  .category-overlay {
    padding: 14px;
  }

  .category-overlay h3 {
    font-size: 0.95rem;
  }

  .video-card {
    margin: 48px auto 0;
    aspect-ratio: 4 / 3;
  }

  .director-copy {
    padding: 24px 20px;
    border-radius: 20px;
  }

  .director-media {
    max-width: 280px;
    border-radius: 20px;
    aspect-ratio: 3 / 4;
  }
}

@media (hover: none) {
  .category-overlay {
    opacity: 1;
    transform: none;
  }
}
</style>