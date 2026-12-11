<script setup lang="ts">
import banner1 from '../../../assets/services/can.png'
import designGuidelineImage from '../../../../public/public/images/services/service2.png'
import BannerSlide from '../components/ServicesBanners.vue'
import ContactBackground from '../../home/components/ContactBackground.vue'

interface DesignTip {
  step: string
  title: string
  description: string
}

const packagingTips: DesignTip[] = [
  {
    step: '01',
    title: 'Choose the Right Packaging Style',
    description:
      'The starting vessel or shape makes a major difference to the final product. Starting with a distinctive container makes it much easier to create an eye-catching shelf presence.'
  },
  {
    step: '02',
    title: 'Check Container Printing Capabilities',
    description:
      'Different beverage containers have limits on printable colors and textures. For example, many aluminum can manufacturing lines print up to 6 or 7 colors.'
  },
  {
    step: '03',
    title: 'Design a Clear Brand Logo',
    description:
      'Define what your brand stands for, who your target consumers are, and what core emotion or message you want your new beverage to convey.'
  },
  {
    step: '04',
    title: 'Put Key Claims Front & Center',
    description:
      'Decide what your packaging must communicate immediately—such as "ALL NATURAL"—and place that primary message clearly on the front panel without clutter.'
  },
  {
    step: '05',
    title: 'Keep Labels Clean & Well-Organized',
    description:
      'Avoid overcrowding the front label with too much text. Keep the front simple and impactful while organizing detailed nutrition and product information on the side and back.'
  }
]
</script>

<template>
  <BannerSlide/>
  <section class="cg-service-page pb-5">
    <!-- Breadcrumb Bar -->
    <!-- <div class="cg-breadcrumb-bar py-3 mb-4 mb-lg-5">
      <div class="container">
        <nav aria-label="breadcrumb">
          <ol class="breadcrumb mb-0 small fw-medium">
            <li class="breadcrumb-item">
              <router-link to="/" class="cg-crumb-link">Home</router-link>
            </li>
            <li class="breadcrumb-item">
              <router-link to="/service/beverage-products-development" class="cg-crumb-link">
                Services
              </router-link>
            </li>
            <li class="breadcrumb-item active text-success fw-semibold" aria-current="page">
              Packaging Designer
            </li>
          </ol>
        </nav>
      </div>
    </div> -->

    <!-- Main Content -->
    <div class="container">
      <!-- Section 1: Overview + Image -->
      <div class="row g-4 g-lg-5 align-items-center mb-5">
        <div class="col-12 col-lg-6 text-start">
          <span class="cg-service-tag text-uppercase mb-2 d-inline-block">
            <span class="cg-brush-heading is-active">
              <span class="cg-brush-label">Packaging Designer</span>
              <svg
                class="brush-stroke"
                viewBox="0 0 240 16"
                preserveAspectRatio="none"
                aria-hidden="true"
              >
                <path
                  d="M3 10.5C68 4.2 152 3.8 237 9.2C239 9.4 239 12.6 236 12.9C151 9.5 69 10.4 4 14.3C1 14.5 1 10.7 3 10.5Z"
                  fill="currentColor"
                />
              </svg>
            </span>
          </span>

          <h1 class="cg-service-title mb-3">
            Are you looking for beverage packaging options or a great beverage packaging designer?
          </h1>

          <p class="cg-service-text mb-3">
            Each member of our core design team has spent most of their professional career creating packaging, with decades of hands-on experience in the beverage industry.
          </p>

          <p class="cg-service-text mb-4">
            Whether you are launching a new beverage brand or refreshing an existing product line, we help you select the ideal container format, optimize print specifications, and create export-ready packaging artwork.
          </p>

          <router-link to="/contact" class="btn cg-cta-btn px-4 py-2 fw-semibold">
            Discuss Your Packaging Design
          </router-link>
        </div>

        <div class="col-12 col-lg-6">
          <div class="cg-service-img-box">
            <img
              :src="banner1"
              alt="Beverage Packaging Design - Chau Giang Food"
              class="img-fluid w-100 h-100 object-fit-cover"
            />
          </div>
        </div>
      </div>

      <!-- Section 2: Design Guidelines (Left) + Image (Right) -->
      <div class="cg-highlight-panel p-4 p-lg-5 rounded-4 text-start">
        <div class="row g-4 g-lg-5 align-items-stretch">
          <!-- Cột trái: Design Guidelines + 5 Tips -->
          <div class="col-12 col-lg-7">
            <div class="mb-4">
              <span class="cg-tips-subtitle text-uppercase fw-bold">Design Guidelines</span>
              <h2 class="cg-tips-heading mt-1 mb-0">
                Useful Tips for Great Beverage Packaging Design
              </h2>
            </div>

            <div class="d-flex flex-column gap-3">
              <div
                v-for="tip in packagingTips"
                :key="tip.step"
                class="cg-pillar-item p-3 p-md-4 rounded-3 bg-white d-flex align-items-start gap-3"
              >
                <span class="cg-pillar-num flex-shrink-0">{{ tip.step }}</span>
                <div>
                  <h3 class="cg-pillar-title mb-1">{{ tip.title }}</h3>
                  <p class="cg-pillar-desc mb-0">{{ tip.description }}</p>
                </div>
              </div>
            </div>
          </div>

          <!-- Cột phải: Hình ảnh minh họa -->
          <div class="col-12 col-lg-5">
            <div class="cg-guideline-img-box h-100">
              <img
                :src="designGuidelineImage"
                alt="Useful Tips for Great Beverage Packaging Design"
                class="img-fluid w-100 h-100 object-fit-cover"
              />
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>
  <ContactBackground/>
</template>

<style scoped>
.cg-service-page {
  background-color: #ffffff;
  color: #1e3928;
}

/* .cg-breadcrumb-bar {
  background-color: #f4f9f2;
  border-bottom: 1px solid #dcead6;
} */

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

.cg-brush-heading {
  position: relative;
  display: inline-block;
}

.cg-brush-label {
  position: relative;
  z-index: 2;
}

.brush-stroke {
  position: absolute;
  left: 0;
  bottom: 0;
  width: 100%;
  height: 8px;
  color: #8cc540;
  z-index: 1;
  pointer-events: none;
  opacity: 0;
  clip-path: inset(0 100% 0 0);
  transform: rotate(-1.5deg);
  transition:
    clip-path 0.32s cubic-bezier(0.22, 1, 0.36, 1),
    opacity 0.18s ease;
}

.cg-brush-heading:hover .brush-stroke,
.cg-brush-heading.is-active .brush-stroke {
  opacity: 0.9;
  clip-path: inset(0 0% 0 0);
}

.cg-service-title {
  color: #05733b;
  font-size: clamp(1.65rem, 2.6vw, 2.25rem);
  font-weight: 700;
  line-height: 1.3;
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



.cg-tips-subtitle {
  color: #8cc540;
  font-size: 0.8rem;
  letter-spacing: 0.08em;
}

.cg-tips-heading {
  color: #05733b;
  font-size: clamp(1.35rem, 2.2vw, 1.85rem);
  font-weight: 700;
}

.cg-pillar-item {
  border: 1px solid #dcead6;
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.cg-pillar-item:hover {
  transform: translateY(-3px);
  box-shadow: 0 8px 20px rgba(5, 115, 59, 0.08);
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
  font-size: 1.1rem;
  font-weight: 700;
}

.cg-pillar-desc {
  color: #46594e;
  font-size: 0.94rem;
  line-height: 1.6;
}

.cg-guideline-img-box {
  min-height: 360px;
  border-radius: 16px;
  overflow: hidden;
  border: 1px solid #dcead6;
  background-color: #ffffff;
  box-shadow: 0 12px 28px rgba(5, 115, 59, 0.1);
}
</style>