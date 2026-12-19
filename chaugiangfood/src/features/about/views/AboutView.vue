<script setup lang="ts">
import { useI18n } from 'vue-i18n'
import bgImage from '../../../assets/social image - square/caydua.png'
import _35th from '../../../assets/social image - square/35thanni.png'
import chainuoc from '../../../assets/social image - square/chainuoc.png'
import flashcon from '../../../assets/social image - square/flashcon.png'
import star from '../../../assets/social image - square/star.png'
import freedesign from '../../../assets/social image - square/freedesign.png'
import oemodm from '../../../assets/social image - square/oemodm.png'
import CredentialBook from '../../certificates/components/Certificate.vue'

import ContactViewHome from '../../home/components/ContactBackground.vue'

const { t } = useI18n()

interface WhyChooseItem {
  title: string
  subtitle: string
  icon: string
  alt: string
}

const whyChooseItems: WhyChooseItem[] = [
  {
    title: 'FREE SAMPLE',
    subtitle: 'Product testing & flavor evaluation before bulk order',
    icon: chainuoc,
    alt: 'Free Sample'
  },
  {
    title: 'OEM - ODM',
    subtitle: 'Custom beverage formulas & private label manufacturing',
    icon: oemodm,
    alt: 'OEM ODM'
  },
  {
    title: 'FREE LABEL DESIGN',
    subtitle: 'Packaging & label concepts tailored to your brand',
    icon: freedesign,
    alt: 'Free Label Design'
  },
  {
    title: 'HIGH QUALITY',
    subtitle: 'Modern production lines & strict food safety standards',
    icon: star,
    alt: 'High Quality'
  },
  {
    title: 'FLASH DELIVERY',
    subtitle: 'Reliable export logistics & timely dispatch schedules',
    icon: flashcon,
    alt: 'Flash Delivery'
  }
]
</script>

<template>
  <div class="cg-about-overview">
    <!-- Hero Banner 3 lớp -->
    <section class="hero-banner">
      <!-- Lớp 1: Ảnh nền biển, đồi và 2 cây dừa hai bên -->
      <img :src="bgImage" alt="Chau Giang Background" class="hero-bg" fetchpriority="high" />

      <!-- Lớp 2: Nội dung chữ ở khoảng trống bầu trời phía trên -->
       
      <div class="hero-content">
        <h1>{{ t('about.title') }}</h1>
        <p>
          {{ t('about.intro') }}
        </p>
      </div>

      <!-- Lớp 3: Số 35th nằm đè lên mặt biển & bãi cát -->
      <!-- <div class="hero-35th">
        <img loading="lazy" decoding="async" :src="_35th" alt="35th Anniversary" />
      </div> -->
    </section>

    <!-- Why choose us -->
    <section class="content-section py-5">
      <div class="container py-2 py-lg-4">
        <div class="text-center mb-5">
          <h2 class="section-title mb-2">{{ t('about.why') }}</h2>
        </div>

        <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-5 g-4">
          <div v-for="item in whyChooseItems" :key="item.title" class="col">
            <div class="why-card h-100 text-center p-4">
              <div class="why-icon-wrap mx-auto mb-3">
                <img loading="lazy" decoding="async" :src="item.icon" :alt="item.alt" class="why-icon-img" />
              </div>
              <h3 class="why-card-title mb-2">
                {{ item.title === 'FREE SAMPLE' ? t('about.sample')
                  : item.title === 'OEM - ODM' ? t('about.oem')
                  : item.title === 'FREE LABEL DESIGN' ? t('about.design')
                  : item.title === 'HIGH QUALITY' ? t('about.quality')
                  : t('about.delivery') }}
              </h3>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Chứng nhận / Sổ chứng chỉ -->
    <CredentialBook />
      <ContactViewHome/>
  </div>
</template>

<style scoped>
.cg-about-overview {
  color: #19332a;
}

/* 1. Hero Banner */
.hero-banner {
  position: relative;
  height: 1620px;
  width: 100%;
  overflow: hidden;
}

.hero-bg {
  width: 100%;
  max-height: 1920px;
  object-fit: cover;
  display: block;
}

.hero-content {
  position: absolute;
  top: clamp(10%, 17vw, 20%);
  left: 55%;
  transform: translateX(-50%);
  width: min(90%, 920px);
  padding: 16px 24px;
  text-align: justify;
  z-index: 2;
}



.hero-content h1 {
  color: #05733b;
  font-size: clamp(1.35rem, 2.4vw, 2.25rem);
  font-weight: 400;
  line-height: 1.25;
  margin-bottom: 50px;
  text-align: center;
}

.hero-content p {
  color: #8CC540;
  font-size: 28px;
  line-height: 40px;
  margin-bottom: 0;
}

.hero-35th {
  position: absolute;
  bottom:-6%;
  left: 52%;
  transform: translateX(-50%);
  width: 1460px;
  min-width: 1100px;
  z-index: 3;
  pointer-events: none;
  filter: drop-shadow(0 10px 18px rgba(0, 0, 0, 0.16));
}

.hero-35th img {
  width: 100%;
  height: auto;
  display: block;
}

.section-kicker {
  display: inline-block;
  font-size: 0.75rem;
  font-weight: 800;
  letter-spacing: 0.15em;
  margin-bottom: 6px;
}

.section-title {
  color: #05733b;
  font-size: clamp(1.6rem, 2.8vw, 2.25rem);
  font-weight: 800;
}

.section-subtitle {
  max-width: 580px;
  font-size: 0.95rem;
}

.why-card {
  height: 400px;
  transition: transform 0.22s ease, box-shadow 0.22s ease;
}

.why-card:hover {
  transform: translateY(-5px);
}

.why-icon-wrap {
  width: 300px;
  height:300px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 12px;
}

.why-icon-img {
  width: 100%;
  height: 100%;
  object-fit: contain;
  display: block;
}

.why-card-title {
  font-size: 0.95rem;
  font-weight: 800;
  letter-spacing: 0.04em;
}

.why-card-desc {
  color: #5a6c61;
  font-size: 0.85rem;
  line-height: 1.55;
}

@media (max-width: 767.98px) {
  .hero-bg {
    min-height: 520px;
  }

  .hero-content {
    top: 5%;
    padding: 14px 16px;
  }

  .hero-35th {
    bottom: 4%;
    width: clamp(130px, 42%, 220px);
  }
}
</style>