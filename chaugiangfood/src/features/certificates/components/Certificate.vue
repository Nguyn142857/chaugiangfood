<script setup lang="ts">
import { useI18n } from 'vue-i18n'
import credentialbook from '../../../assets/social image - square/cer book copy.png'
import ApprovedBYCOSTCOWINMARt from './ApprovedBYCOSTCOWINMARt.vue';
import GlobalABrand from '../../../assets/social image - square/globalbrands.png'
import AnimatedNumber from '../../../components/common/AnimatedNumber.vue'
const { t } = useI18n()
</script>

<template>
  <section class="credentials-section" aria-label="Certifications and Global Reach">
    <div class="credentials-container">
      <p class="credentials-intro">
        {{ t('certificates.aboutcontent') }}
      </p>

      <!-- Hàng 1: Credential Book -->
      <div class="media-row">
        <img
          :src="credentialbook"
          alt="Credential Book"
          class="credential-book-img"
          loading="lazy"
        />
      </div>

      <!-- Hàng 2: Approved by Costco Walmart -->
      <div class="media-row">
        <ApprovedBYCOSTCOWINMARt/>
      </div>

      <p class="global-subtitle">
        {{t('certificates.global') }}
      </p>

      <!-- Hàng 3: Global Brands + Stats Row ngay bên dưới -->
      <div class="global-showcase">
        <img
          :src="GlobalABrand"
          alt="Global Brands"
          class="global-brands-img"
          loading="lazy"
        />

        <div class="stats-row">
          <div class="stat-item">
            <p class="stat-value"><AnimatedNumber :value="1990" :duration="1800" /></p>
            <p class="stat-label">{{t('certificates.since') }}</p>
          </div>
          <div class="stat-item">
            <p class="stat-value"><AnimatedNumber :value="4" suffix="+" :pad-start="2" /></p>
            <p class="stat-label">{{t('certificates.factories') }}</p>
          </div>
          <div class="stat-item">
            <p class="stat-value"><AnimatedNumber :value="100" suffix="+" /></p>
            <p class="stat-label">{{t('certificates.nations') }}</p>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.credentials-section {
  padding: 2.5rem 0 3.5rem;
  color: #23332a;
}

.credentials-container {
  width: min(1920px, calc(100% - 40px));
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2rem;
}

.credentials-intro {
  max-width: 1920px;
  margin: 0;
  color: #000;
  font-size: clamp(1rem, 1.4vw, 1.15rem);
  line-height: 1.8;
  text-align: center;
  font-weight: 500;
}

/* Mỗi ảnh nằm một hàng riêng biệt, căn giữa */
.media-row {
  display: flex;
  justify-content: center;
  width: 100%;
}

.credential-book-img {
  display: block;
  width: min(100%, 1420px);
  height: auto;
  border-radius: 12px;
  object-fit: contain;
}

.approved-badge-img {
  display: block;
  width: min(100%, 1920px);
  height: auto;
  border-radius: 12px;
  object-fit: contain;
}

.global-subtitle {
  margin: 0.25rem 0 0;
  color: #08733c;
  font-size: clamp(1.15rem, 2vw, 1.5rem);
  font-weight: 700;
  line-height: 1.35;
  text-align: center;
}

/* Khối Global Brands + Stats Row xếp dọc dưới ảnh */
.global-showcase {
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1.25rem;
}

.global-brands-img {
  display: block;
  width: min(100%, 1420px);
  height: auto;
  border-radius: 14px;
  object-fit: contain;
}

.stats-row {
  width: min(100%, 1200px);
  padding: 1.5rem 1.25rem;
  border-radius: 16px;
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 1.5rem;
  text-align: center;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.25rem;
}

.stat-value {
  margin: 0;
  font-size: clamp(1.75rem, 3.5vw, 2.75rem);
  font-weight: 700;
  line-height: 1.15;
  color: #08733c;
}

.stat-label {
  margin: 0;
  font-size: clamp(0.95rem, 1.4vw, 1.15rem);
  font-weight: 600;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  color: #1e3928;
}

.stats-stack {
  width: 100%;
  height: 1200px;
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.stats-media {
  width: 100%;
  height: 100%;
  overflow: hidden;
  border-radius: 16px;
}

.coconut-bg-img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center;
}

@media (max-width: 760px) {
  .stats-media {
    aspect-ratio: 16 / 9;
    max-height: none;
  }

  .stats-row {
    grid-template-columns: 1fr;
    gap: 1.25rem;
  }
}

@media (max-width: 480px) {
  .credentials-container {
    width: calc(100% - 28px);
  }
}
</style>