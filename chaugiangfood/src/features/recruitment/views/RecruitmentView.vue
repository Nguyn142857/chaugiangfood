<script setup lang="ts">
import { useI18n } from 'vue-i18n'
import AnimatedNumber from '../../../components/common/AnimatedNumber.vue'
// Đổi đường dẫn này thành ảnh banner nhà máy / sản phẩm của bạn nếu có
import heroBannerBg from '../../../assets/social image - square/aboutushome3.jpg'
import { useJobApplication } from '../composables/useJobApplication'
import { formatDeadline, listDetails } from '../utils/jobFormat'

const googleMapsUrl =
  'https://www.google.com/maps/place/C%C3%B4ng+ty+TNHH+Ch%E1%BA%BF+Bi%E1%BA%BFn+L%C6%B0%C6%A1ng+Th%E1%BB%B1c+Th%E1%BB%B1c+Ph%E1%BA%A9m+Th%C6%B0%C6%A1ng+M%E1%BA%A1i+Ch%C3%A2u+Giang/@10.9255145,106.5359885,17z'
const mapSrc = 'https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3917.4977238616325!2d106.5376515!3d10.925725199999999!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x3174d54f5b284dd9%3A0x8a2b57778172399f!2zQ8O0bmcgdHkgVE5ISCBDaOG6vyBCaeG6v24gTMawxqFuZyBUaOG7sWMgVGjhu7FjIFBo4bqpbSBUaMawxqFuZyBN4bqhaSBDaMOidSBHaWFuZw!5e0!3m2!1svi!2s!4v1796633510320!5m2!1svi!2s'

const { locale, t } = useI18n()

const {
  openJobs,
  jobsLoading,
  jobsErrorMessage,
  loadJobs,
  jobDetailsOpen,
  selectedJobDetails,
  form,
  submitting,
  submitted,
  errorMessage,
  selectedJob,
  showJobDetails,
  closeJobDetails,
  selectJobAndScroll,
  handleFileChange,
  handleSubmit
} = useJobApplication()
</script>

<template>
  <section class="recruitment-page" aria-labelledby="recruitment-heading">
    <!-- Banner mới -->
    <header class="recruitment-banner" :style="{ backgroundImage: `url(${heroBannerBg})` }">
      <div class="recruitment-banner-overlay"></div>

      <div class="recruitment-banner-inner">
        <!-- <nav class="banner-breadcrumbs" aria-label="Điều hướng">
          <router-link :to="{ name: 'home' }"><i class="fa-solid fa-house"></i></router-link>
          <span aria-hidden="true">/</span>
          <span aria-current="page">{{ t('recruitment.careers') }}</span>
        </nav> -->

        <div class="banner-grid">
          <div class="banner-content">
            <span class="banner-pill">{{ t('recruitment.careers') }} · CHÂU GIANG FOOD</span>
            <h1 id="recruitment-heading">
              {{ t('recruitment.titlePrefix') }} <span>Châu Giang Food</span> {{ t('recruitment.titleSuffix') }}
            </h1>
            <p class="banner-lead">
              {{ t('recruitment.lead') }}
            </p>

            <div class="banner-actions">
              <a href="#open-positions" class="banner-btn-primary">
                {{ t('recruitment.viewJobs') }} <span aria-hidden="true">↓</span>
              </a>
              <a href="#application" class="banner-btn-secondary">
                {{ t('recruitment.submitCv') }}
              </a>
            </div>
          </div>

          <div class="banner-highlights">
            <div class="highlight-box">
              <strong>
                <AnimatedNumber :value="openJobs.length" />
              </strong>
              <span>{{ t('recruitment.open') }}</span>
            </div>
            <div class="highlight-box">
              <strong>
                <AnimatedNumber :value="35" suffix="+" />
              </strong>
              <span>{{ t('recruitment.years') }}</span>
            </div>
            <div class="highlight-box">
              <strong>
                <AnimatedNumber :value="50" suffix="+" />
              </strong>
              <span>{{ t('recruitment.markets') }}</span>
            </div>
          </div>
        </div>
      </div>
    </header>

    <div class="recruitment-container">
      <section id="open-positions" class="jobs-section" aria-labelledby="jobs-heading">
        <div class="section-heading">
          <div>
            <p class="section-kicker">{{ t('recruitment.opportunities') }}</p>
            <h2 id="jobs-heading" class="section-title">{{ t('recruitment.positions') }}</h2>
          </div>
          <!-- <span v-if="!jobsLoading && openJobs.length" class="positions-count">
            {{ openJobs.length }} cơ hội
          </span> -->
        </div>

        <p v-if="jobsLoading" class="jobs-state" role="status">{{ t('recruitment.loading') }}</p>

        <div v-else-if="jobsErrorMessage" class="jobs-state jobs-state-error" role="alert">
          {{ jobsErrorMessage }}
          <button type="button" @click="loadJobs">{{ t('common.retry') }}</button>
        </div>

        <p v-else-if="!openJobs.length" class="jobs-state">
          {{ t('recruitment.empty') }}
        </p>

        <div v-else class="jobs-grid">
          <article v-for="job in openJobs" :key="job.id" class="job-card"
            :class="{ 'is-selected': form.position === job.id }">
            <div class="job-card-top">
              <span class="job-badge">{{ job.department }}</span>
              <span class="job-type">{{ job.type }}</span>
            </div>

            <h3 class="job-title">{{ job.title }}</h3>

            <ul class="job-meta">
              <li><i class="bi bi-geo-alt"></i><span>{{ job.location }}</span></li>
              <li><i class="bi bi-cash-stack"></i><span>{{ job.salary }}</span></li>
              <li><i class="bi bi-people"></i><span>{{ job.quantity }} vị trí</span></li>
              <li v-if="formatDeadline(job.deadline)">
                <i class="bi bi-calendar3"></i><span>Hạn nộp {{ formatDeadline(job.deadline) }}</span>
              </li>
            </ul>

            <div v-if="listDetails(job.requirements).length" class="job-highlights">
              <p>{{ t('recruitment.requirements') }}</p>
              <ul>
                <li v-for="item in listDetails(job.requirements).slice(0, 2)" :key="item">
                  {{ item }}
                </li>
              </ul>
            </div>

            <button type="button" class="job-details-btn" @click="showJobDetails(job)">
              <span>{{ t('recruitment.details') }}</span>
              <span aria-hidden="true">⌄</span>
            </button>

            <button type="button" class="apply-quick-btn" @click="selectJobAndScroll(job.id)">
              <span>{{ form.position === job.id ? t('recruitment.selected') : t('recruitment.apply') }}</span>
              <span aria-hidden="true">↗</span>
            </button>
          </article>
        </div>
      </section>

      <div v-if="jobDetailsOpen && selectedJobDetails" class="job-detail-backdrop" @click.self="closeJobDetails">
        <section class="job-detail-modal" role="dialog" aria-modal="true" aria-labelledby="job-detail-title">
          <header class="job-detail-heading">
            <div>
              <p class="section-kicker">{{ t('recruitment.opportunities') }}</p>
              <h2 id="job-detail-title">{{ selectedJobDetails.title }}</h2>
            </div>
            <button type="button" class="job-detail-close" :aria-label="t('recruitment.close')"
              @click="closeJobDetails">
              ×
            </button>
          </header>

          <div class="job-detail-meta">
            <div><small>{{ t('recruitment.department') }}</small><strong>{{ selectedJobDetails.department }}</strong>
            </div>
            <div><small>{{ t('recruitment.location') }}</small><strong>{{ selectedJobDetails.location }}</strong></div>
            <div><small>{{ t('recruitment.type') }}</small><strong>{{ selectedJobDetails.type }}</strong></div>
            <div><small>{{ t('recruitment.salary') }}</small><strong>{{ selectedJobDetails.salary }}</strong></div>
            <div><small>{{ t('recruitment.quantity') }}</small><strong>{{ selectedJobDetails.quantity }}</strong></div>
            <div>
              <small>{{ t('recruitment.deadline') }}</small>
              <strong>{{ formatDeadline(selectedJobDetails.deadline) || t('recruitment.updated') }}</strong>
            </div>
          </div>

          <div class="job-detail-section">
            <h3>{{ t('recruitment.jobRequirements') }}</h3>
            <ul v-if="listDetails(selectedJobDetails.requirements).length">
              <li v-for="(item, index) in listDetails(selectedJobDetails.requirements)" :key="`requirement-${index}`">
                {{ item }}
              </li>
            </ul>
            <p v-else>{{ t('recruitment.updated') }}</p>
          </div>

          <div class="job-detail-section">
            <h3>{{ t('recruitment.benefits') }}</h3>
            <ul v-if="listDetails(selectedJobDetails.benefits).length">
              <li v-for="(item, index) in listDetails(selectedJobDetails.benefits)" :key="`benefit-${index}`">
                {{ item }}
              </li>
            </ul>
            <p v-else>{{ t('recruitment.updated') }}</p>
          </div>

          <footer class="job-detail-actions">
            <button type="button" class="job-detail-cancel" @click="closeJobDetails">{{ t('recruitment.close')
              }}</button>
            <button type="button" class="job-detail-apply" @click="selectJobAndScroll(selectedJobDetails.id)">
              {{ t('recruitment.apply') }} <span aria-hidden="true">→</span>
            </button>
          </footer>
        </section>
      </div>

      <div id="application" ref="formSectionRef" class="apply-grid">
        <section class="apply-form-card" aria-labelledby="application-heading">
          <div class="form-heading">
            <p class="section-kicker">{{ t('recruitment.nextStep') }}</p>
            <h2 id="application-heading">{{ t('recruitment.application') }}</h2>
            <p class="form-subtitle">
              {{ t('recruitment.applicationText') }}
            </p>
          </div>

          <div v-if="selectedJob" class="selected-position">
            <span class="selected-position-icon"><i class="bi bi-briefcase"></i></span>
            <span>
              <small>{{ t('recruitment.applying') }}</small>
              <strong>{{ selectedJob.title }}</strong>
            </span>
            <a href="#open-positions">{{ t('recruitment.changePosition') }}</a>
          </div>

          <form class="apply-form" @submit.prevent="handleSubmit" novalidate>
            <div class="form-row">
              <div class="form-group">
                <label for="app-fullname">{{ t('recruitment.fullName') }} <span class="required">*</span></label>
                <input id="app-fullname" v-model="form.fullName" type="text"
                  :placeholder="locale === 'en' ? 'John Smith' : locale === 'zh' ? '张三' : 'Nguyễn Văn A'"
                  autocomplete="name" required />
              </div>

              <div class="form-group">
                <label for="app-phone">{{ t('recruitment.phone') }} <span class="required">*</span></label>
                <input id="app-phone" v-model="form.phone" type="tel" placeholder="+84 901 234 567" autocomplete="tel"
                  required />
              </div>
            </div>

            <div class="form-row">
              <div class="form-group">
                <label for="app-email">{{ t('recruitment.email') }} <span class="required">*</span></label>
                <input id="app-email" v-model="form.email" type="email" placeholder="candidate@email.com"
                  autocomplete="email" required />
              </div>

              <div class="form-group">
                <label for="app-exp">{{ t('recruitment.experience') }}</label>
                <select id="app-exp" v-model="form.experience">
                  <option value="Mới tốt nghiệp / Dưới 1 năm">Mới tốt nghiệp / Dưới 1 năm</option>
                  <option value="1 - 3 năm">1 - 3 năm</option>
                  <option value="3 - 5 năm">3 - 5 năm</option>
                  <option value="Trên 5 năm">Trên 5 năm</option>
                </select>
              </div>
            </div>

            <div class="form-group">
              <label for="app-position">{{ t('recruitment.position') }} <span class="required">*</span></label>
              <select id="app-position" v-model="form.position" required>
                <option value="" disabled>{{ t('recruitment.choosePosition') }}</option>
                <option v-for="job in openJobs" :key="job.id" :value="job.id">
                  {{ job.title }}
                </option>
              </select>
            </div>

            <div class="form-group">
              <label for="app-cv">{{ t('recruitment.cv') }} <span class="required">*</span></label>
              <label for="app-cv" class="file-upload-box" :class="{ 'has-file': form.cvFile }">
                <i class="bi bi-cloud-arrow-up-fill upload-icon"></i>
                <span v-if="!form.cvFile" class="upload-text">
                  <strong>{{ t('recruitment.upload') }}</strong><br />
                  <small>{{ t('recruitment.fileFormat') }}</small>
                </span>
                <span v-else class="upload-text text-success fw-semibold">
                  <i class="bi bi-file-earmark-check-fill me-1"></i>
                  {{ form.cvFile.name }}
                </span>
                <input id="app-cv" ref="fileInputRef" type="file" accept=".pdf,.doc,.docx" class="visually-hidden"
                  @change="handleFileChange" />
              </label>
            </div>

            <div class="form-group">
              <label for="app-portfolio">Portfolio / LinkedIn</label>
              <input id="app-portfolio" v-model="form.portfolioOrLinkedIn" type="url" placeholder="https://..."
                autocomplete="url" />
            </div>

            <div class="form-group">
              <label for="app-note">{{ t('recruitment.cover') }}</label>
              <textarea id="app-note" v-model="form.coverNote" rows="4"
                :placeholder="t('recruitment.coverPlaceholder')" />
            </div>

            <p v-if="errorMessage" class="form-feedback error-feedback" role="alert">
              {{ errorMessage }}
            </p>
            <p v-if="submitted" class="form-feedback success-feedback" role="status">
              {{ t('recruitment.success') }}
            </p>

            <div class="form-actions">
              <button type="submit" class="submit-button" :disabled="submitting || jobsLoading || !openJobs.length">
                {{ submitting ? t('recruitment.submitting') : t('recruitment.submit') }}
                <span v-if="!submitting" aria-hidden="true">→</span>
              </button>
              <small>{{ t('recruitment.privacy') }}</small>
            </div>
          </form>
        </section>

        <aside class="hr-info-card" aria-label="Đồng hành cùng chúng tôi">
          <header class="hr-card-head">
            <span class="hr-card-eyebrow">{{ t('recruitment.workWithUs') }}</span>
            <h2>{{ t('recruitment.workTitle') }}</h2>
            <p class="info-subtitle">{{ t('recruitment.workSubtitle') }}</p>
          </header>

          <ul class="benefit-list">
            <li>
              <span class="benefit-icon"><i class="bi bi-globe-asia-australia"></i></span>
              <div class="benefit-body">
                <strong>{{ t('recruitment.benefit1') }}</strong>
                <p>{{ t('recruitment.benefit1Text') }}</p>
              </div>
            </li>
            <li>
              <span class="benefit-icon"><i class="bi bi-shield-check"></i></span>
              <div class="benefit-body">
                <strong>{{ t('recruitment.benefit2') }}</strong>
                <p>{{ t('recruitment.benefit2Text') }}</p>
              </div>
            </li>
            <li>
              <span class="benefit-icon"><i class="bi bi-award"></i></span>
              <div class="benefit-body">
                <strong>{{ t('recruitment.benefit3') }}</strong>
                <p>{{ t('recruitment.benefit3Text') }}</p>
              </div>
            </li>
          </ul>

          <div class="hr-meta-block">
            <strong class="hr-meta-title">
              <i class="bi bi-list-check"></i>
              {{ t('recruitment.processTitle') }}
            </strong>
            <ol class="hr-steps">
              <li>
                <span class="hr-step-num">1</span>
                <span class="hr-step-text">{{ t('recruitment.processStep1') }}</span>
              </li>
              <li>
                <span class="hr-step-num">2</span>
                <span class="hr-step-text">{{ t('recruitment.processStep2') }}</span>
              </li>
              <li>
                <span class="hr-step-num">3</span>
                <span class="hr-step-text">{{ t('recruitment.processStep3') }}</span>
              </li>
            </ol>
          </div>

          <div class="hr-meta-block">
            <strong class="hr-meta-title">
              <i class="bi bi-info-circle"></i>
              {{ t('recruitment.workInfoTitle') }}
            </strong>
            <ul class="hr-facts">
              <li>
                <span class="hr-fact-icon"><i class="bi bi-clock"></i></span>
                <span>{{ t('recruitment.workingHours') }}</span>
              </li>
              <li>
                <span class="hr-fact-icon"><i class="bi bi-geo-alt"></i></span>
                <span>{{ t('recruitment.factoryLocation') }}</span>
              </li>
              <li>
                <span class="hr-fact-icon"><i class="bi bi-file-earmark-text"></i></span>
                <span>{{ t('recruitment.cvHint') }}</span>
              </li>
            </ul>
          </div>

          <div class="hr-direct-box">
            <strong class="hr-direct-title">
              <i class="bi bi-headset"></i>
              {{ t('recruitment.support') }}
            </strong>
            <p class="hr-direct-line">{{ t('recruitment.hrDepartment') }} – Châu Giang Food</p>
            <p class="hr-direct-line">
              <a href="mailto:chaugiangfood@gmail.com">
                <i class="bi bi-envelope"></i>
                chaugiangfood@gmail.com
              </a>
            </p>
            <p class="hr-direct-line">
              <a href="tel:+84903722771">
                <i class="bi bi-telephone"></i>
                +(84) 903 722 771
              </a>
              <span class="hr-direct-person">· {{ t('recruitment.contactPerson') }}</span>
            </p>
          </div>
        </aside>
      </div>
    </div>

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
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" stroke-linecap="round"
                      stroke-linejoin="round" />
                    <circle cx="12" cy="10" r="3" />
                  </svg>
                </span>
                <div class="info-body">
                  <strong>{{ t('contact.factory') }}</strong>
                  <a href="https://maps.app.goo.gl/G2pHNDFjTDsPnRrZ7" target="_blank" rel="noopener">
                    {{ t('contact.locate') }}
                  </a>
                </div>
              </li>

              <li class="info-item">
                <span class="info-icon" aria-hidden="true">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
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
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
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
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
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
  </section>
</template>
<style scoped>
.recruitment-page {
  padding: 0 0 2rem;
}

/* ===== BANNER ===== */
.recruitment-banner {
  position: relative;
  min-height: 440px;
  display: flex;
  align-items: center;
  background-size: cover;
  background-position: center;
  background-repeat: no-repeat;
  color: #ffffff;
  overflow: hidden;
}

.recruitment-banner-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    110deg,
    rgba(6, 54, 34, 0.94) 0%,
    rgba(8, 92, 51, 0.86) 55%,
    rgba(13, 115, 62, 0.72) 100%
  );
}

.recruitment-banner-inner {
  position: relative;
  z-index: 1;
  width: min(1180px, calc(100% - 48px));
  margin: 0 auto;
  padding: 52px 0 64px;
}

.banner-breadcrumbs {
  display: flex;
  align-items: center;
  gap: 0.55rem;
  margin-bottom: 2rem;
  font-size: 0.78rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  color: #b7ea6c;
}

.banner-breadcrumbs a {
  color: rgba(255, 255, 255, 0.8);
  text-decoration: none;
}

.banner-breadcrumbs a:hover {
  color: #ffffff;
}

.banner-grid {
  display: grid;
  grid-template-columns: minmax(0, 1.3fr) minmax(280px, 0.7fr);
  gap: 2.5rem;
  align-items: end;
}

.banner-pill {
  display: inline-block;
  padding: 6px 14px;
  margin-bottom: 1rem;
  border-radius: 999px;
  background: rgba(183, 234, 108, 0.16);
  border: 1px solid rgba(183, 234, 108, 0.45);
  color: #b7ea6c;
  font-size: 0.75rem;
  font-weight: 800;
  letter-spacing: 0.14em;
}

.banner-content h1 {
  margin: 0 0 1rem;
  color: #ffffff;
  font-size: clamp(2.1rem, 4.4vw, 3.6rem);
  font-weight: 800;
  line-height: 1.12;
  letter-spacing: -0.03em;
}

.banner-content h1 span {
  color: #b7ea6c;
}

.banner-lead {
  max-width: 620px;
  margin: 0 0 1.75rem;
  color: rgba(255, 255, 255, 0.86);
  font-size: 1.02rem;
  line-height: 1.7;
}

.banner-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.9rem;
}

.banner-btn-primary {
  display: inline-flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0.82rem 1.45rem;
  border-radius: 999px;
  background: #8cc540;
  color: #0e331f;
  font-size: 0.9rem;
  font-weight: 800;
  text-decoration: none;
  transition: transform 0.2s ease, background-color 0.2s ease;
}

.banner-btn-primary:hover {
  background: #a2d857;
  color: #0e331f;
  transform: translateY(-2px);
}

.banner-btn-secondary {
  display: inline-flex;
  align-items: center;
  padding: 0.82rem 1.4rem;
  border-radius: 999px;
  border: 1px solid rgba(255, 255, 255, 0.4);
  background: rgba(255, 255, 255, 0.08);
  color: #ffffff;
  font-size: 0.9rem;
  font-weight: 700;
  text-decoration: none;
  transition: background-color 0.2s ease, border-color 0.2s ease;
}

.banner-btn-secondary:hover {
  background: rgba(255, 255, 255, 0.16);
  border-color: #ffffff;
  color: #ffffff;
}

.banner-highlights {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 0.75rem;
}

.highlight-box {
  padding: 1.15rem 0.9rem;
  border-radius: 14px;
  background: rgba(255, 255, 255, 0.1);
  border: 1px solid rgba(255, 255, 255, 0.18);
  backdrop-filter: blur(8px);
  text-align: center;
}

.highlight-box strong {
  display: block;
  margin-bottom: 0.25rem;
  color: #b7ea6c;
  font-size: clamp(1.5rem, 2.5vw, 2.1rem);
  font-weight: 800;
  line-height: 1.1;
}

.highlight-box span {
  display: block;
  color: rgba(255, 255, 255, 0.85);
  font-size: 0.76rem;
  font-weight: 600;
  line-height: 1.35;
}

/* ===== CONTAINER ===== */
.recruitment-container {
  width: min(1180px, calc(100% - 48px));
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  gap: 4rem;
  padding-top: 64px;
}

.section-heading {
  display: flex;
  align-items: end;
  justify-content: center;
  gap: 20px;
  margin-bottom: 25px;
}

.section-kicker {
  margin: 0 0 8px;
  color: #719a3d;
  font-size: 0.7rem;
  font-weight: 800;
  letter-spacing: 0.15em;
  text-transform: uppercase;
}

.section-title {
  margin: 0;
  color: #19332a;
  font-size: clamp(1.8rem, 3.5vw, 2.6rem);
  font-weight: 700;
  letter-spacing: -0.04em;
}

.positions-count {
  padding: 8px 13px;
  border: 1px solid #dfe8d8;
  border-radius: 999px;
  background: #fff;
  color: #496149;
  font-size: 0.78rem;
  font-weight: 700;
}

/* ===== JOBS STATE ===== */
.jobs-state {
  margin: 0;
  padding: 25px;
  border: 1px dashed #d7e2d4;
  border-radius: 12px;
  color: #65756c;
  text-align: center;
}

.jobs-state-error button {
  margin-left: 10px;
  padding: 7px 12px;
  border: 0;
  border-radius: 999px;
  background: #075b36;
  color: #fff;
  font: inherit;
  font-size: 0.8rem;
  font-weight: 700;
  cursor: pointer;
}

/* ===== JOB CARDS ===== */
.jobs-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 18px;
}

.job-card {
  display: flex;
  flex-direction: column;
  min-height: 100%;
  padding: 23px;
  border: 1px solid #e5ebe1;
  border-radius: 13px;
  background: #ffffff;
  box-shadow: 0 6px 24px rgba(27, 66, 39, 0.045);
  transition: transform 0.2s ease, border-color 0.2s ease, box-shadow 0.2s ease;
}

.job-card:hover,
.job-card.is-selected {
  transform: translateY(-3px);
  border-color: #8dbd4a;
  box-shadow: 0 14px 34px rgba(27, 66, 39, 0.1);
}

.job-card.is-selected {
  background: linear-gradient(180deg, #fbfef8 0%, #fff 60%);
}

.job-card-top {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 0.5rem;
  margin-bottom: 18px;
}

.job-badge {
  max-width: 65%;
  padding: 6px 10px;
  border-radius: 999px;
  background: #eff6e8;
  color: #557a30;
  font-size: 0.69rem;
  font-weight: 700;
  letter-spacing: 0.02em;
}

.job-type {
  padding-top: 4px;
  color: #839087;
  font-size: 0.72rem;
  font-weight: 600;
  text-align: right;
  text-transform: capitalize;
}

.job-title {
  min-height: 3rem;
  margin: 0 0 16px;
  color: #19332a;
  font-size: 1.25rem;
  font-weight: 700;
  line-height: 1.3;
  letter-spacing: -0.02em;
}

.job-meta {
  list-style: none;
  padding: 0;
  margin: 0 0 18px;
  display: flex;
  flex-direction: column;
  gap: 10px;
  color: #65756c;
  font-size: 0.81rem;
}

.job-meta li {
  display: flex;
  align-items: flex-start;
  gap: 9px;
}

.job-meta i {
  width: 16px;
  margin: 1px 0 0;
  color: #759c40;
}

.job-highlights {
  margin: auto 0 18px;
  padding: 13px 14px;
  border-radius: 9px;
  background: #f7f9f4;
}

.job-highlights p {
  margin: 0 0 7px;
  color: #506849;
  font-size: 0.72rem;
  font-weight: 800;
}

.job-highlights ul {
  display: grid;
  gap: 5px;
  margin: 0;
  padding: 0;
  color: #748078;
  font-size: 0.76rem;
  line-height: 1.45;
  list-style: none;
}

.job-highlights li {
  display: -webkit-box;
  overflow: hidden;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 1;
}

.job-details-btn {
  display: flex;
  width: 100%;
  align-items: center;
  justify-content: space-between;
  margin-top: auto;
  padding: 8px 0;
  border: 0;
  background: transparent;
  color: #65756c;
  font: inherit;
  font-size: 0.78rem;
  font-weight: 700;
  text-align: left;
  cursor: pointer;
}

.job-details-btn:hover {
  color: #075b36;
}

.apply-quick-btn {
  display: flex;
  width: 100%;
  align-items: center;
  justify-content: space-between;
  margin-top: 0;
  padding: 12px 0 0;
  border: 0;
  border-top: 1px solid #edf0ea;
  background: transparent;
  color: #075b36;
  font: inherit;
  font-size: 0.82rem;
  font-weight: 700;
  cursor: pointer;
}

.apply-quick-btn:hover {
  text-decoration: underline;
}

.apply-quick-btn span {
  color: #87ae46;
  font-size: 1rem;
}

/* ===== JOB DETAIL MODAL ===== */
.job-detail-backdrop {
  position: fixed;
  z-index: 1200;
  inset: 0;
  display: grid;
  place-items: center;
  overflow-y: auto;
  padding: 20px;
  background: rgba(9, 29, 19, 0.72);
}

.job-detail-modal {
  width: min(100%, 700px);
  max-height: calc(100vh - 40px);
  overflow-y: auto;
  padding: clamp(20px, 4vw, 32px);
  border: 1px solid #e5ebe1;
  border-radius: 18px;
  background: #fff;
  box-shadow: 0 24px 80px rgba(0, 0, 0, 0.24);
}

.job-detail-heading {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 18px;
  margin-bottom: 22px;
}

.job-detail-heading .section-kicker {
  margin-bottom: 7px;
}

.job-detail-heading h2 {
  margin: 0;
  color: #19332a;
  font-size: clamp(1.35rem, 3vw, 1.8rem);
  line-height: 1.25;
}

.job-detail-close {
  flex: 0 0 auto;
  width: 36px;
  height: 36px;
  border: 0;
  border-radius: 10px;
  background: #f1f5f2;
  color: #53645a;
  font-size: 25px;
  line-height: 1;
  cursor: pointer;
}

.job-detail-meta {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
  padding: 16px;
  border-radius: 12px;
  background: #f7f9f4;
}

.job-detail-meta div {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.job-detail-meta small {
  color: #839087;
  font-size: 0.68rem;
  font-weight: 800;
  letter-spacing: 0.04em;
  text-transform: uppercase;
}

.job-detail-meta strong {
  color: #31483b;
  font-size: 0.84rem;
}

.job-detail-section {
  margin-top: 21px;
}

.job-detail-section h3 {
  margin: 0 0 9px;
  color: #19332a;
  font-size: 1rem;
}

.job-detail-section ul {
  display: grid;
  gap: 8px;
  margin: 0;
  padding-left: 20px;
  color: #5d6d63;
  font-size: 0.88rem;
  line-height: 1.65;
}

.job-detail-section p {
  margin: 0;
  color: #839087;
  font-size: 0.85rem;
}

.job-detail-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 26px;
  padding-top: 17px;
  border-top: 1px solid #edf0ea;
}

.job-detail-cancel,
.job-detail-apply {
  min-height: 42px;
  padding: 0 17px;
  border-radius: 999px;
  font: inherit;
  font-size: 0.82rem;
  font-weight: 700;
  cursor: pointer;
}

.job-detail-cancel {
  border: 1px solid #dfe8d8;
  background: #fff;
  color: #53645a;
}

.job-detail-apply {
  border: 0;
  background: #08733c;
  color: #fff;
}

.job-detail-apply:hover {
  background: #075b36;
}

/* ===== APPLY GRID ===== */
.apply-grid {
  display: grid;
  grid-template-columns: minmax(0, 1.25fr) minmax(300px, 0.75fr);
  gap: 22px;
  align-items: start;
}

.apply-form-card,
.hr-info-card {
  border: 1px solid #e5ebe1;
  border-radius: 14px;
  box-shadow: 0 10px 34px rgba(27, 66, 39, 0.055);
}

.apply-form-card {
  padding: clamp(22px, 3.5vw, 38px);
  background: #ffffff;
}

/* ===== FORM HEADING ===== */
.form-heading h2,
.hr-info-card h2 {
  margin: 0;
  color: #19332a;
  font-size: clamp(1.45rem, 2.4vw, 1.85rem);
  font-weight: 700;
  letter-spacing: -0.035em;
}

.form-subtitle {
  max-width: 600px;
  margin: 10px 0 22px;
  color: #728078;
  font-size: 0.88rem;
  line-height: 1.7;
}

/* ===== SELECTED POSITION ===== */
.selected-position {
  display: flex;
  align-items: center;
  gap: 12px;
  margin: 0 0 22px;
  padding: 13px 15px;
  border: 1px solid #dce9cf;
  border-radius: 10px;
  background: #f5f9ef;
}

.selected-position-icon {
  display: grid;
  width: 38px;
  height: 38px;
  flex: 0 0 auto;
  place-items: center;
  border-radius: 9px;
  background: #e6f0d9;
  color: #527d32;
}

.selected-position > span:nth-child(2) {
  display: grid;
  min-width: 0;
  gap: 3px;
}

.selected-position small {
  color: #77914f;
  font-size: 0.62rem;
  font-weight: 800;
  letter-spacing: 0.1em;
}

.selected-position strong {
  overflow: hidden;
  color: #19332a;
  font-size: 0.87rem;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.selected-position a {
  margin-left: auto;
  color: #075b36;
  font-size: 0.75rem;
  font-weight: 700;
  text-decoration: none;
  white-space: nowrap;
}

/* ===== FORM ===== */
.apply-form {
  display: flex;
  flex-direction: column;
  gap: 17px;
}

.form-row {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 14px;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 7px;
  text-align: left;
}

.form-group label {
  color: #354c3f;
  font-size: 0.81rem;
  font-weight: 700;
}

.required {
  color: #c93b2b;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: 12px 13px;
  border: 1px solid #e0e7dc;
  border-radius: 8px;
  background-color: #fff;
  color: #273e32;
  font: inherit;
  font-size: 0.86rem;
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
}

.form-group input::placeholder,
.form-group textarea::placeholder {
  color: #a0aaa3;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #82a94a;
  box-shadow: 0 0 0 3px rgba(140, 197, 64, 0.15);
}

/* ===== FILE UPLOAD ===== */
.file-upload-box {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
  min-height: 130px;
  padding: 20px;
  border: 1.5px dashed #c8d8b8;
  border-radius: 12px;
  background: #fafcf7;
  cursor: pointer;
  transition: border-color 0.2s ease, background-color 0.2s ease;
}

.file-upload-box:hover {
  border-color: #08733c;
  background: #f0f7ec;
}

.file-upload-box.has-file {
  border-style: solid;
  border-color: #08733c;
  background: #eef7ea;
}

.file-upload-box:focus-within {
  outline: 3px solid rgba(140, 197, 64, 0.2);
}

.upload-icon {
  font-size: 1.75rem;
  color: #6d953e;
  margin-bottom: 0.35rem;
}

.upload-text {
  color: #53645a;
  font-size: 0.82rem;
  line-height: 1.4;
}

.upload-text small {
  display: inline-block;
  margin-top: 5px;
  color: #89958b;
}

/* ===== FEEDBACK ===== */
.form-feedback {
  margin: 0;
  padding: 12px 14px;
  border-radius: 10px;
  font-size: 0.88rem;
  font-weight: 600;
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

/* ===== FORM ACTIONS ===== */
.form-actions {
  display: flex;
  align-items: center;
  gap: 16px;
}

.form-actions small {
  color: #849087;
  font-size: 0.7rem;
  line-height: 1.5;
}

.submit-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-height: 47px;
  gap: 18px;
  padding: 0 21px;
  border: 0;
  border-radius: 8px;
  background: #075b36;
  color: #ffffff;
  font: inherit;
  font-size: 0.86rem;
  font-weight: 700;
  cursor: pointer;
  transition: background-color 0.2s ease, transform 0.18s ease;
}

.submit-button:hover:not(:disabled) {
  background: #087343;
  transform: translateY(-1px);
}

.submit-button:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

/* ===== HR INFO CARD (MỚI) ===== */
.hr-info-card {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  padding: clamp(1.5rem, 3vw, 2.25rem);
  border: 1px solid #dcead6;
  border-radius: 20px;
  background: linear-gradient(165deg, #f6faf2 0%, #ffffff 55%, #f3f9ee 100%);
  box-shadow: 0 14px 36px rgba(7, 91, 54, 0.07);
}

.hr-card-head {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
  padding-bottom: 1.25rem;}

.hr-card-eyebrow {
  display: inline-flex;
  align-items: center;
  width: fit-content;
  padding: 5px 12px;
  border-radius: 999px;
  background: rgba(140, 197, 64, 0.14);
  color: #4e7a2c;
  font-size: 0.68rem;
  font-weight: 800;
  letter-spacing: 0.14em;
  text-transform: uppercase;
}

.hr-info-card h2 {
  margin: 0;
  color: #0b3f24;
  font-size: clamp(1.35rem, 2.2vw, 1.65rem);
  font-weight: 800;
  line-height: 1.2;
  letter-spacing: -0.02em;
}

.info-subtitle {
  margin: 0;
  color: #748078;
  font-size: 0.83rem;
  font-weight: 400;
  line-height: 1.65;
}

.benefit-list {
  list-style: none;
  padding: 0;
  margin: 0;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.benefit-list li {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  border-radius: 12px;
  transition: border-color 0.2s ease, transform 0.2s ease, box-shadow 0.2s ease;
}

.benefit-list li:hover {
  transform: translateY(-1px);
}

.benefit-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 38px;
  height: 38px;
  flex-shrink: 0;
  border-radius: 10px;
  background: linear-gradient(135deg, #e6f3d8, #d6ecc1);
  color: #4e7a2c;
  font-size: 1.05rem;
}

.benefit-body strong {
  display: block;
  margin-bottom: 0.2rem;
  color: #284c33;
  font-size: 0.85rem;
  font-weight: 800;
}

.benefit-body p {
  margin: 0;
  color: #7a867e;
  font-size: 0.78rem;
  line-height: 1.55;
}

.hr-meta-block {
  display: flex;
  flex-direction: column;
  gap: 12px;
  border-radius: 14px;
}

.hr-meta-title {
  display: flex;
  align-items: center;
  gap: 8px;
  color: #0b3f24;
  font-size: 0.85rem;
  font-weight: 800;
  letter-spacing: 0.01em;
}

.hr-meta-title i {
  color: #5a8f2e;
  font-size: 1rem;
}

.hr-steps {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.hr-steps li {
  display: flex;
  align-items: center;
  gap: 10px;
  color: #42584c;
  font-size: 0.82rem;
  line-height: 1.45;
}

.hr-step-num {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: #075b36;
  color: #b7ea6c;
  font-size: 0.72rem;
  font-weight: 800;
}

.hr-facts {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.hr-facts li {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  color: #42584c;
  font-size: 0.82rem;
  line-height: 1.5;
}

.hr-fact-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  width: 26px;
  height: 26px;
  border-radius: 8px;
  background: #eef6e7;
  color: #5a8f2e;
  font-size: 0.85rem;
  margin-top: 1px;
}

.hr-direct-box {
  display: flex;
  flex-direction: column;
  gap: 8px;
  padding: 16px 18px;
  border-radius: 14px;
  background: linear-gradient(135deg, #075b36 0%, #0a7a45 100%);
  color: #d9ecd0;
  font-size: 0.8rem;
  box-shadow: 0 10px 24px rgba(7, 91, 54, 0.22);
}

.hr-direct-title {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 2px;
  color: #ffffff;
  font-size: 0.88rem;
  font-weight: 800;
}

.hr-direct-title i {
  color: #b7ea6c;
  font-size: 1rem;
}

.hr-direct-line {
  margin: 0;
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
  line-height: 1.5;
}

.hr-direct-line a {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  color: #ffffff;
  font-weight: 600;
  text-decoration: none;
  transition: color 0.2s ease;
}

.hr-direct-line a:hover {
  color: #b7ea6c;
  text-decoration: underline;
}

.hr-direct-line a i {
  font-size: 0.82rem;
  color: #b7ea6c;
}

.hr-direct-person {
  color: #b7ea6c;
  font-weight: 600;
}

/* ===== CONTACT DETAILS ===== */
.contact-details {
  padding: 4rem 0 5rem;
  background: #ffffff;
}

.contact-container {
  width: min(1180px, calc(100% - 48px));
  margin: 0 auto;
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
  pointer-events: none;
}

.map-card__overlay {
  position: absolute;
  top: 14px;
  left: 14px;
  z-index: 3;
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

.map-card__click-lock {
  position: absolute;
  inset: 0;
  z-index: 2;
  cursor: pointer;
}

/* ===== RESPONSIVE 960 ===== */
@media (max-width: 960px) {
  .banner-grid {
    grid-template-columns: 1fr;
    gap: 1.75rem;
  }

  .jobs-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .apply-grid {
    grid-template-columns: 1fr;
  }

  .hr-info-card {
    display: grid;
    grid-template-columns: 1fr 1fr;
    column-gap: 20px;
    row-gap: 1.25rem;
  }

  .hr-card-head {
    grid-column: 1 / -1;
  }

  .benefit-list {
    grid-column: 1;
  }

  .hr-meta-block:nth-of-type(1) {
    grid-column: 2;
  }

  .hr-meta-block:nth-of-type(2) {
    grid-column: 2;
  }

  .hr-direct-box {
    grid-column: 1 / -1;
  }

  .details-grid {
    grid-template-columns: 1fr;
  }

  .map-card {
    min-height: 340px;
  }
}

/* ===== RESPONSIVE 600 ===== */
@media (max-width: 600px) {
  .recruitment-page {
    padding-bottom: 4rem;
  }

  .recruitment-banner {
    min-height: auto;
  }

  .recruitment-banner-inner,
  .recruitment-container,
  .contact-container {
    width: calc(100% - 32px);
  }

  .recruitment-banner-inner {
    padding: 36px 0 44px;
  }

  .banner-highlights {
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 0.5rem;
  }

  .highlight-box {
    padding: 0.85rem 0.5rem;
  }

  .recruitment-container {
    gap: 3rem;
    padding-top: 44px;
  }

  .section-heading {
    align-items: flex-start;
  }

  .positions-count {
    padding: 6px 9px;
    font-size: 0.68rem;
    white-space: nowrap;
  }

  .jobs-grid {
    grid-template-columns: 1fr;
    gap: 13px;
  }

  .job-card {
    padding: 20px;
  }

  .job-title {
    min-height: auto;
  }

  .apply-form-card {
    padding: 22px 18px;
  }

  .form-row {
    grid-template-columns: 1fr;
  }

  .selected-position {
    align-items: flex-start;
    padding: 11px;
  }

  .selected-position a {
    padding-top: 10px;
  }

  .job-detail-backdrop {
    padding: 10px;
  }

  .job-detail-modal {
    max-height: calc(100vh - 20px);
    padding: 20px 16px;
  }

  .job-detail-actions {
    flex-direction: column-reverse;
  }

  .job-detail-cancel,
  .job-detail-apply {
    width: 100%;
  }

  .form-actions {
    align-items: stretch;
    flex-direction: column;
    gap: 8px;
  }

  .submit-button {
    width: 100%;
  }

  .hr-info-card {
    display: flex;
    padding: 1.35rem 1.15rem;
    border-radius: 16px;
    gap: 1.15rem;
  }

  .benefit-list li {
    padding: 10px 12px;
  }

  .hr-meta-block,
  .hr-direct-box {
    padding: 14px;
  }
}
</style>