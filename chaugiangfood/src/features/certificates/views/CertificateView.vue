<script setup lang="ts">
import credentialbook from '../../../assets/social image - square/cer book copy.png'
import Appoved from '../../../assets/social image - square/approved by costo walmart.gif'
import CoconutPlam from '../../../assets/social image - square/coconut-palm-trees-tropical-background.jpg'
import GlobalABrand from '../../../assets/social image - square/globalbrands.png'
import banner1 from '../../../assets/social image - square/signature mail 1.jpg'
import banner2 from '../../../assets/social image - square/signature mail 2.jpg'
import banner3 from '../../../assets/social image - square/signature mail 3.jpg'
import SlideCertificate from '../components/SlideCertificate.vue'
import CatalogCG from '../../about/components/CatalogCG.vue'
import ContactBackground from '../../home/components/ContactBackground.vue'
import FeaturedProducts from '../../home/components/FeaturedProducts.vue'

interface BannerSlide {
  image: string
  alt: string
  title: string
  description: string
}

const slides: BannerSlide[] = [
  {
    image: banner1,
    alt: 'Chau Giang Food Banner 1',
    title: 'Chau Giang Food Processing Trade Co., Ltd.',
    description: 'Trusted beverage manufacturer & OEM/ODM private label partner in Vietnam.'
  },
  {
    image: banner2,
    alt: 'Chau Giang Food Banner 2',
    title: 'Tropical Vibes in Every Sip',
    description: 'Delivering quality coconut water, fruit juices, and specialty drinks to global markets.'
  },
  {
    image: banner3,
    alt: 'Chau Giang Food Banner 3',
    title: 'News & Events',
    description: 'Latest updates, exhibitions, and milestones from Chau Giang Beverage.'
  }
]
</script>

<template>
  <section class="credentials-section" aria-label="Certifications and Global Reach">
    <div id="cgNewsBannerCarousel" class="carousel slide cg-news-carousel" data-bs-ride="carousel"
      data-bs-interval="4500">
      <!-- Dấu chấm chuyển slide -->
      <div class="carousel-indicators">
        <button v-for="(_, index) in slides" :key="index" type="button" data-bs-target="#cgNewsBannerCarousel"
          :data-bs-slide-to="index" :class="{ active: index === 0 }" :aria-current="index === 0 ? 'true' : undefined"
          :aria-label="`Slide ${index + 1}`"></button>
      </div>

      <!-- Danh sách ảnh -->
      <div class="carousel-inner">
        <div v-for="(slide, index) in slides" :key="index" class="carousel-item" :class="{ active: index === 0 }">
          <img :src="slide.image" class="d-block w-100 cg-carousel-img" :alt="slide.alt" />
          <div class="carousel-caption d-none d-md-block cg-carousel-caption">
            <h5>{{ slide.title }}</h5>
            <p>{{ slide.description }}</p>
          </div>
        </div>
      </div>

      <!-- Nút điều hướng Trái / Phải -->
      <!-- <button class="carousel-control-prev" type="button" data-bs-target="#cgNewsBannerCarousel" data-bs-slide="prev">
        <span class="carousel-control-prev-icon" aria-hidden="true"></span>
        <span class="visually-hidden">Previous</span>
      </button>
      <button class="carousel-control-next" type="button" data-bs-target="#cgNewsBannerCarousel" data-bs-slide="next">
        <span class="carousel-control-next-icon" aria-hidden="true"></span>
        <span class="visually-hidden">Next</span>
      </button> -->
    </div>

    <div class="credentials-container p-5">
      <p class="credentials-intro">
        Chau Giang Food Processing Trade Co Ltd., is proud to hold internationally recognized certifications,
        demonstrating our commitment to food safety,<br /> production processes, and quality management standards. These
        certifications reflect our continuous efforts to deliver<br /> high-quality products that meet the strict
        requirements
        of both domestic and international markets.
      </p>

      <!-- Hàng 1: Credential Book -->
      <div class="media-row">
        <img :src="credentialbook" alt="Credential Book" class="credential-book-img" loading="lazy" />
      </div>

      <!-- Hàng 2: Approved by Costco Walmart -->
      <div class="media-row">
        <img :src="Appoved" alt="Approved by Costco Walmart" class="approved-badge-img" loading="lazy" />
      </div>

      <p class="global-subtitle">
        Chau Giang Food Processing Trade - A trusted partner for 100+ global brands
      </p>

      <!-- Hàng 3: Global Brands + Stats Row ngay bên dưới -->
      <div class="global-showcase">
        <img :src="GlobalABrand" alt="Global Brands" class="global-brands-img" loading="lazy" />

        <div class="stats-row">
          <div class="stat-item">
            <p class="stat-value">1990</p>
            <p class="stat-label">since</p>
          </div>
          <div class="stat-item">
            <p class="stat-value">04+</p>
            <p class="stat-label">Factories</p>
          </div>
          <div class="stat-item">
            <p class="stat-value">100+</p>
            <p class="stat-label">Nations</p>
          </div>
        </div>
      </div>
      <SlideCertificate />
      <div style="width: 1250px;">
        <span style="color: #8CC540; font-size: 3REM;">"We don't just manufacture for our customers.
          We help build their brands with them."</span>
      </div>
      <FeaturedProducts />
      <!-- Hàng 4: Ảnh Coconut Palm riêng phía dưới -->
      <div class="stats-stack">
        <CatalogCG />
      </div>
    </div><ContactBackground/>
  </section>
</template>

<style scoped>
.credentials-section {
  padding: 2 .5rem 0 3.5rem;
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
  color: #23332a;
  font-size: clamp(1rem, 1.4vw, 1.15rem);
  line-height: 1.8;
  text-align: center;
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