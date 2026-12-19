<script setup lang="ts">
import banner1 from '../../../assets/services/can.png'
import danhmuc from "../../../assets/services/service4.png"
import BannerSlide from '../components/ServicesBanners.vue'
import ArrowSV from '../components/ArrowSV.vue'
import ContactBackground from '../../home/components/ContactBackground2.vue'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()
</script>

<template>
  <BannerSlide />
  <section class="cg-service-page pb-5">
    <!-- Main Content -->
    <div class="container">
      <!-- Section 1: Overview + Image -->
      <div class="row g-4 g-lg-5 align-items-center mb-5">
        <div class="col-12 col-lg-6 text-start">
          <h1 class="cg-service-title mb-3">
            {{ t('services.privateLabel') }}
          </h1>
          <p class="cg-service-text mb-4">
            {{ t('services.privateIntro') }}
          </p>

          <router-link to="/contact" class="btn cg-cta-btn px-4 py-2 fw-semibold">
            {{ t('services.consult') }}
          </router-link>
        </div>

        <div class="col-12 col-lg-6">
          <div class="cg-service-img-box">
            <img
              :src="banner1" fetchpriority="high"
              alt="Beverage Products Development - Chau Giang Food"
              class="img-fluid w-100 h-100 object-fit-cover"
            />
          </div>
        </div>
      </div>

      <!-- Section 2: Key Pillars (1 - 2 - 3 ở trên, ảnh ở dưới) -->
      <div class="cg-highlight-panel p-4 p-lg-5 rounded-4">
        <div class="row g-4 text-start">
          <div class="col-12 col-md-4">
            <div class="cg-pillar-item h-100">
              <span class="cg-pillar-num">01</span>
              <h3 class="cg-pillar-title mt-2">{{ t('services.rnd') }}</h3>
              <p class="cg-pillar-desc mb-0">
                {{ t('services.rndText') }}
              </p>
            </div>
          </div>

          <div class="col-12 col-md-4">
            <div class="cg-pillar-item h-100">
              <span class="cg-pillar-num">02</span>
              <h3 class="cg-pillar-title mt-2">{{ t('services.packaging') }}</h3>
              <p class="cg-pillar-desc mb-0">
                {{ t('services.packagingText') }}
              </p>
            </div>
          </div>

          <div class="col-12 col-md-4">
            <div class="cg-pillar-item h-100">
              <span class="cg-pillar-num">03</span>
              <h3 class="cg-pillar-title mt-2">{{ t('services.production') }}</h3>
              <p class="cg-pillar-desc mb-0">
                {{ t('services.productionText') }}
              </p>
            </div>
          </div>
        </div>

        <!-- Ảnh nằm dưới 3 mục 01 - 02 - 03 -->
        <div class="mt-4 pt-2 text-center">
          <div class="cg-service-img-box">
            <img loading="lazy" decoding="async"
              :src="danhmuc"
              alt="Private Label Process - Chau Giang Food"
              class="img-fluid w-100"
            />
          </div>
        </div>
      </div>
    </div>
    <ArrowSV/>
    <ContactBackground/>
  </section>
</template>

<style scoped>
.cg-service-page {
  background-color: #ffffff;
  color: #1e3928;
}

.cg-breadcrumb-bar {
  background-color: #f4f9f2;
  border-bottom: 1px solid #dcead6;
}

.cg-crumb-link {
  color: #53645a;
  text-decoration: none;
}

.cg-crumb-link:hover {
  color: #05733b;
  text-decoration: underline;
}

.cg-service-tag {
  background-color: rgba(140, 197, 64, 0.2);
  color: #05733b;
  font-size: 0.78rem;
  font-weight: 700;
  letter-spacing: 0.08em;
  padding: 5px 12px;
  border-radius: 999px;
}

.cg-service-title {
  color: #05733b;
  font-size: clamp(1.75rem, 2.8vw, 2.4rem);
  font-weight: 700;
  line-height: 1.25;
}

.cg-service-text {
  color: #3f5247;
  font-size: 1rem;
  line-height: 1.7;
}

.cg-cta-btn {
  background-color: #05733b;
  color: #ffffff;
  border-radius: 8px;
  border: none;
  transition: background-color 0.2s ease, transform 0.2s ease;
}

.cg-cta-btn:hover {
  background-color: #045c2f;
  color: #ffffff;
  transform: translateY(-2px);
}

.cg-service-img-box {
  border-radius: 16px;
  overflow: hidden;
  border: 1px solid #dcead6;
  background-color: #f7fbf5;
  box-shadow: 0 12px 28px rgba(5, 115, 59, 0.1);
}

.cg-pillar-num {
  display: inline-block;
  font-size: 0.85rem;
  font-weight: 800;
  color: #ffffff;
  background: linear-gradient(135deg, #05733b 0%, #8cc540 100%);
  padding: 4px 10px;
  border-radius: 6px;
}

.cg-pillar-title {
  color: #05733b;
  font-size: 1.15rem;
  font-weight: 700;
}

.cg-pillar-desc {
  color: #46594e;
  font-size: 0.94rem;
  line-height: 1.6;
}
</style>