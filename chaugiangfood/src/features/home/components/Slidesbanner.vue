<script setup lang="ts">
import { ref } from 'vue'
import banner1 from '../../../assets/bac1a5d616ade4ce79ed07ee6bd32870c5c5da16.jpg'
import BanneImageNews1 from '../../../assets/social image - square/signature mail 1.jpg'
import BanneImageNews2 from '../../../assets/social image - square/signature mail 2.jpg'
import BanneImageNews3 from '../../../assets/social image - square/signature mail 3.jpg'

interface BannerSlide {
  image: string
  alt: string
  title: string
  description: string
}

const slides: BannerSlide[] = [
  {
    image: BanneImageNews1,
    alt: 'Chau Giang Food Banner 1',
    title: 'Chau Giang Food Processing Trade Co., Ltd.',
    description: 'Trusted beverage manufacturer & OEM/ODM private label partner in Vietnam.'
  },
  {
    image: BanneImageNews2,
    alt: 'Chau Giang Food Banner 2',
    title: 'Tropical Vibes in Every Sip',
    description: 'Delivering quality coconut water, fruit juices, and specialty drinks to global markets.'
  },
  {
    image: BanneImageNews3,
    alt: 'Chau Giang Food Banner 3',
    title: 'News & Events',
    description: 'Latest updates, exhibitions, and milestones from Chau Giang Beverage.'
  }
]

const activeIndex = ref(0)
const fallbackBanner = banner1

function prevSlide() {
  activeIndex.value = (activeIndex.value - 1 + slides.length) % slides.length
}

function nextSlide() {
  activeIndex.value = (activeIndex.value + 1) % slides.length
}

function goToSlide(index: number) {
  activeIndex.value = index
}
</script>

<template>
  <section class="cg-hero position-relative">
    <div class="cg-hero-slides">
      <div
        v-for="(slide, idx) in slides"
        :key="idx"
        class="cg-hero-slide"
        :class="{ 'is-active': idx === activeIndex }"
      >
        <img
          :src="slide.image || fallbackBanner"
          class="w-100 d-block cg-hero-img"
          :alt="slide.alt"
        />
      </div>
    </div>

    <div class="cg-hero-overlay d-flex align-items-center">
      <div class="container text-start text-white">
        <!-- <span class="cg-hero-badge text-uppercase">Chau Giang Food Processing Trade</span>
        <h1 class="TVIES mt-2 mb-3">{{ slides[activeIndex].title }}</h1> -->
        <p class="cg-hero-sub mb-4">
          <!-- {{ slides[activeIndex].description }} -->
        </p>
        <!-- <div class="d-flex flex-wrap gap-2">
          <a href="#featured-products" class="btn cg-btn-lime fw-semibold px-4 py-2">
            Explore Products
          </a>
          <a href="#contact-section" class="btn btn-outline-light fw-semibold px-4 py-2">
            OEM / ODM Inquiry
          </a>
        </div> -->
      </div>
    </div>


    <!-- <div class="cg-hero-overlay d-flex align-items-center">
      <div class="container text-start text-white">
        <span class="cg-hero-badge text-uppercase">Chau Giang Food Processing Trade</span>
        <h1 class="TVIES mt-2 mb-3">{{ slides[activeIndex].title }}</h1>
        <p class="cg-hero-sub mb-4">
          {{ slides[activeIndex].description }}
        </p>
        <div class="d-flex flex-wrap gap-2">
          <a href="#featured-products" class="btn cg-btn-lime fw-semibold px-4 py-2">
            Explore Products
          </a>
          <a href="#contact-section" class="btn btn-outline-light fw-semibold px-4 py-2">
            OEM / ODM Inquiry
          </a>
        </div>
      </div>
    </div> -->

    <!-- Dots chuyển slide -->
    <div class="cg-hero-dots" role="tablist" aria-label="Banner slides">
      <button
        v-for="(slide, idx) in slides"
        :key="idx"
        type="button"
        class="cg-hero-dot"
        :class="{ 'is-active': idx === activeIndex }"
        :aria-label="`Slide ${idx + 1}: ${slide.title}`"
        @click="goToSlide(idx)"
      ></button>
    </div>
  </section>
</template>

<style scoped>
.cg-hero {
  position: relative;
  overflow: hidden;
}

.cg-hero-slides {
  position: relative;
  width: 100%;
}

.cg-hero-slide {
  display: none;
  width: 100%;
}

.cg-hero-slide.is-active {
  display: block;
}

.cg-hero-img {
  min-height: 420px;
  max-height: 620px;
  object-fit: cover;
}

.cg-hero-overlay {
  position: absolute;
  inset: 0;
  /* background: linear-gradient(
    90deg,
    rgba(12, 46, 26, 0.78) 0%,
    rgba(12, 46, 26, 0.35) 60%,
    rgba(12, 46, 26, 0.1) 100%
  ); */
  z-index: 1;
}

/* .cg-hero-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    90deg,
    rgba(12, 46, 26, 0.78) 0%,
    rgba(12, 46, 26, 0.35) 60%,
    rgba(12, 46, 26, 0.1) 100%
  );
  z-index: 1;
} */

.cg-hero-badge {
  display: inline-block;
  background: rgba(140, 197, 64, 0.25);
  border: 1px solid #8CC540;
  color: #d9f3b4;
  font-size: 0.78rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  padding: 5px 12px;
  border-radius: 999px;
}

.TVIES {
  font-size: clamp(2rem, 4.5vw, 3.2rem);
  color: #8CC540;
  font-weight: 300;
  letter-spacing: 0.5px;
}

.cg-hero-sub {
  max-width: 540px;
  font-size: 1rem;
  color: rgba(255, 255, 255, 0.9);
}

.cg-btn-lime {
  background-color: #8CC540;
  border: none;
  color: #163322;
}

.cg-btn-lime:hover {
  background-color: #9ed455;
  color: #163322;
}

.cg-hero-arrow {
  position: absolute;
  top: 50%;
  transform: translateY(-50%);
  z-index: 2;
  width: 42px;
  height: 42px;
  border-radius: 50%;
  border: 1px solid rgba(255, 255, 255, 0.45);
  background: rgba(12, 46, 26, 0.45);
  color: #ffffff;
  font-size: 1.5rem;
  line-height: 1;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: background-color 0.2s ease;
}

.cg-hero-arrow:hover {
  background: rgba(140, 197, 64, 0.85);
  color: #163322;
}

.cg-hero-prev {
  left: 16px;
}

.cg-hero-next {
  right: 16px;
}

.cg-hero-dots {
  position: absolute;
  bottom: 18px;
  left: 50%;
  transform: translateX(-50%);
  z-index: 2;
  display: flex;
  gap: 8px;
}

.cg-hero-dot {
  width: 10px;
  height: 10px;
  border-radius: 999px;
  border: none;
  background: rgba(255, 255, 255, 0.45);
  cursor: pointer;
  transition: width 0.2s ease, background-color 0.2s ease;
}

.cg-hero-dot.is-active {
  width: 26px;
  background: #8CC540;
}
</style>