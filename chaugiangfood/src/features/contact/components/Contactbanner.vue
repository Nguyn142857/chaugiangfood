<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import fallbackBannerImage from '../../../assets/banner-dua.jpg'
import newsBannerBg from '../../../../public/public/images/customer_information/customer_imformation.png'
import BanneImageNews1 from '../../../assets/social image - square/signature mail 1.jpg'
import BanneImageNews2 from '../../../assets/social image - square/signature mail 2.jpg'
import BanneImageNews3 from '../../../assets/social image - square/signature mail 3.jpg'

export interface ContactBannerSlide {
  image: string
  alt: string
  tag: string
  title: string
  description: string
}

interface Props {
  slides?: ContactBannerSlide[]
  kicker?: string
  heading?: string
  subtitle?: string
  autoplay?: boolean
  intervalMs?: number
}

const props = withDefaults(defineProps<Props>(), {
  autoplay: true,
  intervalMs: 4500
})

const { t } = useI18n()

const defaultSlides: ContactBannerSlide[] = [
  {
    image: BanneImageNews1,
    alt: 'Chau Giang Food Banner 1',
    tag: 'CHAU GIANG BEVERAGE',
    title: 'Chau Giang Food Processing Trade Co., Ltd.',
    description: 'Trusted beverage manufacturer & OEM/ODM private label partner in Vietnam.'
  },
  {
    image: BanneImageNews2,
    alt: 'Chau Giang Food Banner 2',
    tag: 'GLOBAL QUALITY',
    title: 'Tropical Vibes in Every Sip',
    description: 'Delivering quality coconut water, fruit juices, and specialty drinks to global markets.'
  },
  {
    image: BanneImageNews3,
    alt: 'Chau Giang Food Banner 3',
    tag: 'OEM / ODM & EXPORT',
    title: 'Direct B2B Partnership',
    description: 'HACCP & ISO 22000 certified production at Tan Phu Trung Industrial Park, Cu Chi.'
  }
]

const activeSlides = computed<ContactBannerSlide[]>(() =>
  props.slides && props.slides.length ? props.slides : defaultSlides
)

const currentIndex = ref(0)
const isPaused = ref(false)
let timerId: number | null = null

const activeSlide = computed<ContactBannerSlide>(() => {
  const list = activeSlides.value
  return list[currentIndex.value % list.length] || defaultSlides[0]
})

function goToSlide(index: number) {
  const total = activeSlides.value.length
  if (!total) return
  currentIndex.value = ((index % total) + total) % total
}

function nextSlide() {
  goToSlide(currentIndex.value + 1)
}

function startAutoplay() {
  stopAutoplay()
  if (!props.autoplay || activeSlides.value.length <= 1) return
  timerId = window.setInterval(() => {
    if (!isPaused.value) {
      nextSlide()
    }
  }, props.intervalMs)
}

function stopAutoplay() {
  if (timerId !== null) {
    window.clearInterval(timerId)
    timerId = null
  }
}

function handleImageError(event: Event) {
  const img = event.currentTarget
  if (img instanceof HTMLImageElement && img.getAttribute('src') !== fallbackBannerImage) {
    img.src = fallbackBannerImage
  }
}

onMounted(() => {
  startAutoplay()
})

onUnmounted(() => {
  stopAutoplay()
})
</script>

<template>
  <section
    class="news-hero contact-banner-hero"
    :style="{ '--news-hero-bg': `url(${newsBannerBg})` }"
    @mouseenter="isPaused = true"
    @mouseleave="isPaused = false"
  >
    <div class="news-hero-grain" aria-hidden="true"></div>
    <div class="news-shell news-hero-inner">
      <div class="news-hero-text">
        <p class="news-kicker">
          <span class="dot"></span>
          {{ props.kicker || t('contact.banner.kicker', 'CHÂU GIANG FOOD · CONTACT') }}
        </p>
        <h1>
          {{ props.heading || activeSlide.title }}
          <span class="hero-accent">.</span>
        </h1>
        <p class="news-subtitle">
          {{ props.subtitle || activeSlide.description }}
        </p>

        <div v-if="activeSlides.length > 1" class="banner-slide-controls" role="tablist" aria-label="Banner slides">
          <button
            v-for="(slide, index) in activeSlides"
            :key="`ctrl-${index}`"
            type="button"
            role="tab"
            :aria-selected="index === currentIndex"
            :class="{ 'is-active': index === currentIndex }"
            @click="goToSlide(index)"
          >
            {{ slide.tag }}
          </button>
        </div>
      </div>

      <!-- Collage 3 ảnh bất đối xứng -->
      <div class="news-hero-collage" aria-hidden="true">
        <figure
          v-for="(slide, index) in activeSlides.slice(0, 3)"
          :key="index"
          class="collage-item"
          :class="[
            `collage-item-${index + 1}`,
            { 'is-focused': index === currentIndex % Math.min(activeSlides.length, 3) }
          ]"
          @click="goToSlide(index)"
        >
          <img
            :src="slide.image || fallbackBannerImage"
            :alt="slide.alt"
            @error="handleImageError"
          />
          <figcaption>
            <span class="collage-tag">{{ slide.tag }}</span>
            <strong>{{ slide.title }}</strong>
          </figcaption>
        </figure>
      </div>
    </div>
  </section>
</template>

<style scoped>
.contact-banner-hero {
  --news-green: #05733b;
  --news-green-dark: #043d22;
  --news-lime: #8cc540;
  --news-lime-soft: #d8f59a;
  --news-ink: #10281d;
  color: var(--news-ink);
}

.news-shell {
  width: min(1620px, calc(100% - 48px));
  margin: 0 auto;
}

.news-hero {
  position: relative;
  padding: 76px 0 60px;
  background:
    linear-gradient(
      180deg,
      rgba(255, 255, 255, 0.85) 0%,
      rgba(246, 250, 243, 0.25) 50%,
      rgba(4, 35, 19, 0.78) 100%
    ),
    radial-gradient(1000px 380px at 15% -10%, rgba(140, 197, 64, 0.2), transparent 60%),
    radial-gradient(800px 400px at 100% 0%, rgba(5, 115, 59, 0.12), transparent 55%),
    var(--news-hero-bg) center / cover no-repeat;
  overflow: hidden;
}

.news-hero-grain {
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(rgba(5, 115, 59, 0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(5, 115, 59, 0.04) 1px, transparent 1px);
  background-size: 48px 48px;
  mask-image: radial-gradient(ellipse at 50% 0%, #000 30%, transparent 75%);
  pointer-events: none;
}

.news-hero-inner {
  position: relative;
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 1.05fr);
  align-items: center;
  gap: 56px;
}

.news-hero-text {
  max-width: 580px;
}

.news-kicker {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  margin: 0 0 18px;
  padding: 6px 12px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.88);
  color: var(--news-green);
  font-size: 0.78rem;
  font-weight: 800;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  box-shadow: 0 4px 14px rgba(4, 35, 19, 0.08);
}

.news-kicker .dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: var(--news-lime);
  box-shadow: 0 0 0 4px rgba(140, 197, 64, 0.22);
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { box-shadow: 0 0 0 4px rgba(140, 197, 64, 0.22); }
  50%      { box-shadow: 0 0 0 8px rgba(140, 197, 64, 0.08); }
}

.news-hero h1 {
  margin: 0 0 20px;
  font-size: clamp(2.6rem, 5.2vw, 4.35rem);
  font-weight: 900;
  line-height: 1.04;
  letter-spacing: -0.035em;
  color: var(--news-green-dark);
  -webkit-text-stroke: 3px rgba(255, 255, 255, 0.96);
  paint-order: stroke fill;
  text-shadow:
    0 6px 24px rgba(255, 255, 255, 0.9),
    0 12px 32px rgba(4, 35, 19, 0.22);
}

.hero-accent {
  color: var(--news-lime);
  -webkit-text-stroke: 3px var(--news-green-dark);
  paint-order: stroke fill;
}

.news-subtitle {
  margin: 0;
  color: var(--news-ink);
  font-size: clamp(1.06rem, 1.45vw, 1.24rem);
  font-weight: 600;
  line-height: 1.68;
  -webkit-text-stroke: 0.6px rgba(255, 255, 255, 0.85);
  paint-order: stroke fill;
  text-shadow:
    0 2px 12px rgba(255, 255, 255, 0.95),
    0 6px 20px rgba(4, 35, 19, 0.16);
}

.banner-slide-controls {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 22px;
}

.banner-slide-controls button {
  padding: 6px 14px;
  border: 1px solid rgba(5, 115, 59, 0.25);
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.85);
  color: var(--news-green-dark);
  font: inherit;
  font-size: 0.72rem;
  font-weight: 800;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  cursor: pointer;
  transition: all 0.2s ease;
}

.banner-slide-controls button:hover {
  border-color: var(--news-green);
  background: #ffffff;
}

.banner-slide-controls button.is-active {
  background: var(--news-green);
  border-color: var(--news-green);
  color: #ffffff;
  box-shadow: 0 6px 16px rgba(5, 115, 59, 0.24);
}

/* Collage 3 ảnh */
.news-hero-collage {
  position: relative;
  display: grid;
  grid-template-columns: repeat(6, 1fr);
  grid-template-rows: repeat(6, 1fr);
  gap: 14px;
  height: 460px;
}

.collage-item {
  position: relative;
  margin: 0;
  overflow: hidden;
  border-radius: 18px;
  border: 2px solid transparent;
  background: #dfe9dd;
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.14);
  cursor: pointer;
  transition: transform 0.45s ease, border-color 0.3s ease, box-shadow 0.3s ease;
}

.collage-item.is-focused {
  border-color: var(--news-lime);
  box-shadow: 0 22px 48px rgba(4, 35, 19, 0.28);
}

.collage-item img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.7s ease;
}

.collage-item:hover img {
  transform: scale(1.06);
}

.collage-item-1 {
  grid-column: 1 / 5;
  grid-row: 1 / 5;
  z-index: 3;
}

.collage-item-2 {
  grid-column: 4 / 7;
  grid-row: 2 / 5;
  z-index: 2;
  margin-top: 28px;
}

.collage-item-3 {
  grid-column: 2 / 6;
  grid-row: 5 / 7;
  z-index: 1;
  margin-left: 22px;
}

.collage-item figcaption {
  position: absolute;
  inset: auto 0 0 0;
  padding: 14px 16px;
  background: linear-gradient(to top, rgba(4, 61, 34, 0.9), transparent);
  color: #fff;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.collage-tag {
  font-size: 0.62rem;
  font-weight: 800;
  letter-spacing: 0.14em;
  color: var(--news-lime-soft);
}

.collage-item figcaption strong {
  font-size: 0.84rem;
  font-weight: 700;
  line-height: 1.3;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

@media (max-width: 1024px) {
  .news-hero-inner {
    grid-template-columns: 1fr;
    gap: 36px;
  }

  .news-hero-collage {
    height: 380px;
  }
}

@media (max-width: 640px) {
  .news-hero {
    padding: 48px 0 32px;
  }

  .news-hero-collage {
    height: 300px;
  }

  .collage-item-2 {
    margin-top: 18px;
  }

  .collage-item-3 {
    margin-left: 12px;
  }

  .news-shell {
    width: calc(100% - 32px);
  }
}
</style>