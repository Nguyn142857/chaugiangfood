<script setup lang="ts">
import bgImage from '../../../assets/social image - square/caydua.png'
import _35th from '../../../assets/social image - square/35thanni.png'
import chainuoc from '../../../assets/social image - square/chainuoc.png'
import flashcon from '../../../assets/social image - square/flashcon.png'
import star from '../../../assets/social image - square/star.png'
import freedesign from '../../../assets/social image - square/freedesign.png'
import oemodm from '../../../assets/social image - square/oemodm.png'
import CredentialBook from '../../certificates/components/Certificate.vue'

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
      <img :src="bgImage" alt="Chau Giang Background" class="hero-bg" />

      <!-- Lớp 2: Nội dung chữ ở khoảng trống bầu trời phía trên -->
      <div class="hero-content">
        <span class="hero-kicker">Our family</span>
        <h1>COur family
          Chau Giang Food Processing Trade Company was established in 1990, is an enterprise with over 30 years of
          experience in the industry of producing all kinds of domestic and international branded beverage products. .
          Currently, Chau Giang has been expanding production lines, continuing to improve production processes to meet
          international standards to promote exports to markets around the world, ensuring standards. in terms of
          design, product quality and price.</h1>
          <p>
            Established in111, Chau Giang Food Processing Trade Company, with more than 35 years
            of experience, is currently expanding its cutting-edge production line system and fostering
            its growth into international markets, while continuously delivering the highest level of
            customer service to meet product quality and global demand.
          </p>
      </div>

      <!-- Lớp 3: Số 35th nằm đè lên mặt biển & bãi cát -->
      <div class="hero-35th">
        <img :src="_35th" alt="35th Anniversary" />
      </div>
    </section>

    <!-- Why choose us -->
    <section class="content-section py-5">
      <div class="container py-2 py-lg-4">
        <div class="text-center mb-5">
          <span class="section-kicker">OUR ADVANTAGES</span>
          <h2 class="section-title mb-2">Why choose us ?</h2>
          <p class="section-subtitle mx-auto mb-0">
            End-to-end beverage manufacturing support built for global partners and private labels.
          </p>
        </div>

        <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-5 g-4">
          <div v-for="item in whyChooseItems" :key="item.title" class="col">
            <div class="why-card h-100 text-center p-4">
              <div class="why-icon-wrap mx-auto mb-3">
                <img :src="item.icon" :alt="item.alt" class="why-icon-img" />
              </div>
              <h3 class="why-card-title mb-2">{{ item.title }}</h3>
              <p class="why-card-desc mb-0">{{ item.subtitle }}</p>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Chứng nhận / Sổ chứng chỉ -->
    <CredentialBook />
  </div>
</template>

<style scoped>
.cg-about-overview {
  background-color: #fbfcf8;
  color: #19332a;
}

/* 1. Hero Banner */
.hero-banner {
  position: relative;
  width: 100%;
  overflow: hidden;
  background-color: #eef6ea;
}

.hero-bg {
  width: 100%;
  min-height: 440px;
  max-height: 780px;
  object-fit: cover;
  display: block;
}

.hero-content {
  position: absolute;
  top: 9%;
  left: 50%;
  transform: translateX(-50%);
  width: min(92%, 720px);
  padding: 20px 26px;
  border-radius: 18px;
  background: rgba(255, 255, 255, 0.8);
  backdrop-filter: blur(8px);
  border: 1px solid rgba(255, 255, 255, 0.9);
  box-shadow: 0 12px 30px rgba(17, 62, 34, 0.12);
  text-align: center;
  z-index: 2;
}

.hero-kicker {
  display: inline-block;
  margin-bottom: 6px;
  padding: 3px 12px;
  border-radius: 999px;
  background: rgba(140, 197, 64, 0.22);
  color: #05733b;
  font-size: 0.72rem;
  font-weight: 800;
  letter-spacing: 0.14em;
}

.hero-content h1 {
  color: #05733b;
  font-size: clamp(1.35rem, 2.5vw, 2.15rem);
  font-weight: 800;
  line-height: 1.25;
  margin-bottom: 10px;
}

.hero-content p {
  color: #244232;
  font-size: clamp(0.85rem, 1.05vw, 0.98rem);
  line-height: 1.6;
  margin-bottom: 0;
}

.hero-35th {
  position: absolute;
  bottom: 5%;
  left: 50%;
  transform: translateX(-50%);
  width: clamp(150px, 28%, 420px);
  z-index: 3;
  pointer-events: none;
  filter: drop-shadow(0 10px 18px rgba(0, 0, 0, 0.16));
}

.hero-35th img {
  width: 100%;
  height: auto;
  display: block;
}

/* 2. Why Choose Us */
.content-section {
  background: linear-gradient(180deg, #f5faef 0%, #fbfcf8 100%);
  border-bottom: 1px solid #e2ede0;
}

.section-kicker {
  display: inline-block;
  color: #6e9a38;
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
  color: #5c6f64;
  font-size: 0.95rem;
}

.why-card {
  background: #ffffff;
  border: 1px solid #dcead6;
  border-radius: 16px;
  box-shadow: 0 6px 18px rgba(5, 115, 59, 0.05);
  transition: transform 0.22s ease, box-shadow 0.22s ease, border-color 0.22s ease;
}

.why-card:hover {
  transform: translateY(-5px);
  border-color: #8cc540;
  box-shadow: 0 14px 28px rgba(5, 115, 59, 0.12);
}

.why-icon-wrap {
  width: 72px;
  height: 72px;
  border-radius: 18px;
  background: #f3f9ee;
  border: 1px solid #d7e8cf;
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
  color: #05733b;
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
    border-radius: 14px;
  }

  .hero-35th {
    bottom: 4%;
    width: clamp(130px, 42%, 220px);
  }
}
</style>