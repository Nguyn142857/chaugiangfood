<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import bgImage from '../../../assets/social image - square/caydua.png'
import _35th from '../../../assets/social image - square/35thanni-cropped.png'
import chainuoc from '../../../assets/social image - square/chainuoc.png'
import flashcon from '../../../assets/social image - square/flashcon.png'
import star from '../../../assets/social image - square/star.png'
import freedesign from '../../../assets/social image - square/freedesign.png'
import oemodm from '../../../assets/social image - square/oemodm.png'
import ourProducts from '../../../assets/services/service4.png'
import SlideCertificate from '../../certificates/components/SlideCertificate.vue'
import ContactViewHome from '../../home/components/ContactBackground.vue'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()


interface WhyChooseItem {
  title: string
  subtitle: string
  icon: string
  alt: string
}

const factorySlides = [
  '/public/images/introduce/our_factory_2.jpg',
  '/public/images/introduce/our_factory_3.jpg',
  '/public/images/introduce/our_factory_4.jpg',
  '/public/images/introduce/our_factory_5.jpg',
  '/public/images/introduce/our_factory_6.jpg'
]

const activeFactorySlide = ref(0)
let factorySlideTimer: number | undefined

function showFactorySlide(index: number) {
  activeFactorySlide.value = (index + factorySlides.length) % factorySlides.length
}

onMounted(() => {
  factorySlideTimer = window.setInterval(() => {
    showFactorySlide(activeFactorySlide.value + 1)
  }, 4000)
})

onBeforeUnmount(() => {
  if (factorySlideTimer !== undefined) {
    window.clearInterval(factorySlideTimer)
  }
})

const whyChooseItems: WhyChooseItem[] = [
  {
    title: 'HIGH QUALITY',
    subtitle:
      'Product quality is always developed by CG Food to meet national and international requirements. We are certain that our products will have a natural flavor, be highly nutritious, and follow the latest trends in the market.',
    icon: star,
    alt: 'High Quality'
  },
  {
    title: 'FAST DELIVERY',
    subtitle:
      'In order to ensure the leading time in accordance with client requests, CG Food has a sizable packing and labeling area. We also have a skilled logistic crew on hand to assist you whenever you need it.',
    icon: flashcon,
    alt: 'Fast Delivery'
  },
  {
    title: 'FLEXIBLE PACKAGING',
    subtitle:
      'We consistently satisfy the demands for product packaging from clients across the global market by combining modernism and experience. Our employees are trained to catch up with recent trends of packing specification.',
    icon: freedesign,
    alt: 'Flexible Packaging'
  },
  {
    title: 'FREE SAMPLE',
    subtitle:
      'Because their satisfaction makes us happy, we only deliver the best products to our consumers. In order for the model to rapidly reach clients, we always select the best shipping services.',
    icon: chainuoc,
    alt: 'Free Sample'
  },
  {
    title: 'OEM - ODM',
    subtitle: 'CG Food provides comprehensive OEM and ODM beverage manufacturing solutions tailored to the needs of each market. From exclusive formula R&D to private label packaging in aluminum cans and PET bottles, our team accompanies you throughout every stage of production, helping partners launch export-standard products with stable supply capacity.',
    icon: oemodm,
    alt: 'OEM ODM'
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
        <h1>{{ t('about.family') }}</h1>
        <p>
          {{ t('about.familyIntro') }}
        </p>
      </div>

      <!-- Lớp 3: Số 35th nằm đè lên mặt biển & bãi cát -->
      <!-- <div class="hero-35th">
        <img loading="lazy" decoding="async" :src="_35th" alt="35th Anniversary" />
      </div> -->
    </section>

    <section class="story-section">
      <div class="container pt-5 pb-4">
        <div class="products-text-block text-center mx-auto">
          <h2 class="section-title mb-3">{{ t('about.products') }}</h2>
          <p class="mb-0">
            {{ t('about.productsIntro') }}
          </p>
        </div>
      </div>

      <div class="w-100 pb-5">
        <img loading="lazy" decoding="async" :src="ourProducts" alt="Chau Giang products" class="products-banner-img" />
      </div>
    </section>

    <section class="story-section certifications-section">
      <div class="container py-5">
        <h2 class="section-title text-center">{{ t('about.certifications') }}</h2>
        <p class="certifications-copy">
        </p>
        <SlideCertificate />
      </div>
    </section>

    <section class="story-section">
      <div class="container py-5">
        <div class="story-grid story-grid-reverse">
          <div class="factory-carousel" aria-label="Chau Giang factory images">
            <div class="factory-slide-frame">
              <img loading="lazy" decoding="async" v-for="(image, index) in factorySlides" :key="image" :src="image"
                :alt="`Chau Giang factory ${index + 1}`" class="factory-slide"
                :class="{ active: activeFactorySlide === index }" />
            </div>
            <div class="factory-dots" aria-label="Factory slide navigation">
              <button v-for="(_, index) in factorySlides" :key="index" type="button" class="factory-dot"
                :class="{ active: activeFactorySlide === index }" :aria-label="`Show factory image ${index + 1}`"
                @click="showFactorySlide(index)" />
            </div>
          </div>
          <div>
            <h2 class="section-title">{{ t('about.factory') }}</h2>
            <p>
              {{ t('about.factoryIntro1') }}
            </p>
            <p>
              {{ t('about.factoryIntro2') }}
            </p>
            <p>
              {{ t('about.factoryIntro3') }}
            </p>
          </div>
        </div>
      </div>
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
                {{ item.title === 'HIGH QUALITY' ? t('about.quality')
                  : item.title === 'FAST DELIVERY' ? t('about.delivery')
                  : item.title === 'FLEXIBLE PACKAGING' ? t('about.packaging')
                  : item.title === 'FREE SAMPLE' ? t('about.sample')
                  : t('about.oem') }}
              </h3>
              <!-- <p class="why-card-desc">{{ item.subtitle }}</p> -->
            </div>
          </div>
        </div>
      </div>
    </section>
    <ContactViewHome/>
  </div>
</template>

<style scoped>
.products-text-block {
  max-width: 1420px;
}

.products-text-block p {
  color: #42584c;
  font-size: clamp(1rem, 1.35vw, 1.15rem);
  line-height: 1.8;
}

.products-banner-img {
  width: 100%;
  max-width: 1920px;
  height: auto;
  margin: 0 auto;
  display: block;
  object-fit: cover;
}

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
  top: clamp(5%, 10vw, 15%);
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
  bottom: 5%;
  left: 70%;
  transform: translateX(-50%);
  width: 1460px;
  min-width: 1100px;
  z-index: 3;
  pointer-events: none;
  filter: drop-shadow(0 10px 18px rgba(0, 0, 0, 0.16));
}

.hero-35th img {
  width: 100%;
  max-width: 750PX;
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
  align-items: center;
}

.section-subtitle {
  max-width: 580px;
  font-size: 0.95rem;
}

.story-section {
  text-align: left;
  background: #ffffff;
}
.story-section h2 {
  text-align: Center;
  background: #ffffff;
}

.story-grid {
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
  align-items: center;
  gap: clamp(2rem, 5vw, 5rem);
}

.story-grid p,
.certifications-copy {
  color: #42584c;
  font-size: clamp(1rem, 1.35vw,1.25rem);
  line-height: 1.8;
  font-weight: 500;
}

.story-image {
  display: block;
  width: 100%;
  max-height: 620px;
  object-fit: contain;
}

.factory-carousel {
  width: 100%;
}

.factory-slide-frame {
  position: relative;
  width: 100%;
  aspect-ratio: 4 / 3;
  overflow: hidden;
  border-radius: 16px;
  background: #eef3ef;
}

.factory-slide {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  opacity: 0;
  transition: opacity 0.5s ease;
}

.factory-slide.active {
  opacity: 1;
}

.factory-dots {
  display: flex;
  justify-content: center;
  gap: 8px;
  margin-top: 14px;
}

.factory-dot {
  width: 10px;
  height: 10px;
  padding: 0;
  border: 0;
  border-radius: 50%;
  background: #a7b7ac;
  cursor: pointer;
  transition: background-color 0.2s ease, transform 0.2s ease;
}

.factory-dot.active {
  background: #05733b;
  transform: scale(1.2);
}

.certifications-copy {
  margin: 1.5rem auto 0;
  text-align: center;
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
  height: 300px;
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
  font-size: 0.95rem;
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

  .story-grid {
    grid-template-columns: 1fr;
  }

  .story-grid-reverse .story-image {
    order: 2;
  }
}
</style>