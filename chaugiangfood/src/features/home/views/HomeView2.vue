<script setup lang="ts">
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import aboutImage1 from '../../../assets/social image - square/aboutushome1.jpg'
import aboutImage2 from '../../../assets/social image - square/aboutushome2.jpg'
import aboutImage3 from '../../../assets/social image - square/aboutushome3.jpg'
import aboutImage4 from '../../../assets/social image - square/aboutushome4.jpg'
import directorImage from '../../../assets/social image - square/cô Tứ.jpg'
import SlideBanner from '../components/Slidesbanner.vue'
import FeaturedProductsSection from '../../products/components/FeaturedProductsSection.vue'
import ContactBackground from '../../home/components/ContactBackground.vue'

const { t } = useI18n()

const stats = computed(() => [
  { value: '36+', label: t('home.experience') },
  { value: '4+', label: t('home.factories') },
  { value: '50+', label: t('home.markets') },
  { value: '100+', label: t('home.brands') }
])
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
            </div> -->
          </div>
        </div>
      </div>
    </section>

    <FeaturedProductsSection />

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
            <h2>{{ t('home.foundername') }}</h2>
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
          <iframe
            src="https://www.youtube.com/embed/lYsEiGUrlJY?rel=0"
            title="Chau Giang Food Company Profile"
            allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
            allowfullscreen
          ></iframe>
        </div>
      </div>
    </section>

    <ContactBackground />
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
  font-weight: 500;
  line-height: 1.5;
  letter-spacing: 0.16em;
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

.about-section {
  background: #ffffff;
}

.about-section.section-padding {
  padding-bottom: 24px;
}

.about-section .eyebrow,
.about-section .eyebrow.light {
  color: var(--lime-dark);
  font-weight: 700;
}

.director-section.section-padding {
  padding-top: 24px;
  max-width: 1440px;
  width: 100%;
  margin-inline: auto;
}

/* Tỷ lệ 3 phần ảnh - 7 phần chữ trên desktop, kéo khung ảnh cao bằng chữ */
.about-grid {
  display: grid;
  grid-template-columns: minmax(0, 3.5fr) minmax(0, 6.5fr);
  gap: 40px;
  align-items: stretch;
}

.about-gallery {
  width: 100%;
  height: 100%;
  min-width: 0;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 14px;
  align-items: stretch;
}

.gallery-col {
  width: 100%;
  height: 100%;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.gallery-col img {
  width: 100%;
  min-height: 0;
  display: block;
  border-radius: 18px;
  border: 1px solid #cce3d3;
  object-fit: cover;
  box-shadow: 0 14px 32px rgba(5, 115, 59, 0.08);
}

.ratio-3-4 {
  flex: 4 1 0%;
}

.ratio-4-3 {
  flex: 3 1 0%;
}

.about-copy {
  height: 100%;
  min-width: 0;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-start;
  text-align: left;
  padding: clamp(28px, 4vw, 48px);
  border-radius: 28px;
  color: var(--body-copy);
  line-height: 1.5;
  background: rgba(140, 197, 64, 0.3);
  border: 1px solid #cce3d3;
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.08);
}

.about-copy h2 {
  margin: 12px 0 20px;
  color: var(--green);
  font-size: clamp(2.2rem, 4vw, 3.1rem);
  font-weight: 800;
  line-height: 1.2;
  letter-spacing: -0.035em;
}

.about-copy p {
  width: 100%;
  max-width: 820px;
  margin: 0 0 18px;
  color: var(--body-copy);
  font-size: clamp(1.05rem, 1.45vw, 1.4rem);
  font-weight: 500;
  line-height: 1.55;
}

.about-copy p:last-child {
  margin-bottom: 0;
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
  margin-top: 24px;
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
  color: var(--lime-dark);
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
  border: 1px solid #cce3d3;
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.12);
}

.director-media img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center top;
  display: block;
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
  color: #8CC540;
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

@media (max-width: 991.98px) {
  .section-padding {
    padding: 72px 0;
  }

  .section-heading,
  .about-grid,
  .director-card {
    grid-template-columns: 1fr;
  }

  .about-grid {
    gap: 40px;
  }

  .about-gallery,
  .gallery-col {
    height: auto;
  }

  .ratio-3-4 {
    flex: none;
    aspect-ratio: 3 / 4;
  }

  .ratio-4-3 {
    flex: none;
    aspect-ratio: 4 / 3;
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

  .stats-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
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

  .stats-grid {
    grid-template-columns: 1fr;
  }

  .intro-actions {
    align-items: flex-start;
    flex-direction: column;
  }

  .video-card {
    margin: 48px auto 0;
    aspect-ratio: 4 / 3;
  }

  .about-copy,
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