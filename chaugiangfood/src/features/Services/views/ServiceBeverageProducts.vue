<script setup lang="ts">
import banner1 from '../../../assets/services/service4.png'
import ServicesBanners from '../components/ServicesBanners.vue';
</script>

<template>
  <ServicesBanners />
  <section class="cg-service-page pb-5">
    <!-- Breadcrumb Bar -->
    <div class="cg-breadcrumb-bar py-3 mb-4 mb-lg-5">
      <div class="container">
        <nav aria-label="breadcrumb">
          <ol class="breadcrumb mb-0 small fw-medium">
            <li class="breadcrumb-item">
              <router-link to="/" class="cg-crumb-link">Home</router-link>
            </li>
            <li class="breadcrumb-item">
              <router-link to="/services" class="cg-crumb-link">Services</router-link>
            </li>
            <li class="breadcrumb-item active text-success fw-semibold" aria-current="page">
              Beverage Products Development
            </li>
          </ol>
        </nav>
      </div>
    </div>

    <!-- Main Content -->
    <div class="container">
      <!-- Section 1: Overview + Image -->
      <div class="row justify-content-center mb-5">
        <div class="col-12 col-lg-9 text-start">
          <div class="text-center">
            <h1 class="cg-service-title mb-3 is-active">
              <span class="cg-service-title-text">Beverage Products Development</span>
              <svg class="brush-stroke" viewBox="0 0 240 16" preserveAspectRatio="none" aria-hidden="true">
                <path
                  d="M3 10.5C68 4.2 152 3.8 237 9.2C239 9.4 239 12.6 236 12.9C151 9.5 69 10.4 4 14.3C1 14.5 1 10.7 3 10.5Z"
                  fill="currentColor" />
              </svg>
            </h1>
          </div>

          <p class="cg-service-text mb-3">
            Are you launching a new beverage brand or scaling an existing beverage business? We understand you may have
            many questions about formulation, packaging, manufacturing, and market entry. Contact us today for a free
            consultation with our beverage industry specialists.
          </p>

          <p class="cg-service-text mb-4">
            Our multidisciplinary team brings together experienced R&amp;D food scientists, packaging design and
            development specialists, production and logistics managers, and export sales experts working closely with
            global retail and distribution partners.
          </p>

          <!-- Ảnh nằm giữa 2 đoạn văn -->
          <div class="cg-service-img-box my-4 my-lg-5 mx-auto">
            <img :src="banner1" alt="Beverage Products Development - Chau Giang Food"
              class="img-fluid w-100 h-100 object-fit-cover" />
          </div>

          <p class="cg-service-text mb-4">
            Are you beginning a new beverage company or are you already the owner of one? We know you probably have a
            lot of inquiries about developing, manufacturing or marketing your new beverage brand. Make an appointment
            with our beverage industry experts right away for a free consultation.
          </p>

          <p class="cg-service-text mb-4">
            Our team includes an experienced R&amp;D team, professionals in the design and development of beverage
            packaging, and experts in the management of beverage production. Chau Giang Food Processing Trade Co. is
            always the best choice for your long-term development.
          </p>

          <div class="text-center mt-4">
            <router-link to="/contact" class="btn cg-cta-btn px-4 py-2 fw-semibold">
              Request Free Consultation
            </router-link>
          </div>
        </div>
      </div>

      <!-- Section 2: Key Pillars (Thay cho đoạn lặp ý bên dưới) -->
      <div class="cg-highlight-panel p-4 p-lg-5 rounded-4">
        <div class="row g-4 text-start">
          <div class="col-12 col-md-4">
            <div class="cg-pillar-item h-100">
              <span class="cg-pillar-num">01</span>
              <h3 class="cg-pillar-title mt-2">R&amp;D &amp; Custom Formulation</h3>
              <p class="cg-pillar-desc mb-0">
                Tailored recipes for coconut water, fruit juices, aloe vera, plant-based milk, coffee, tea, and
                functional drinks meeting FDA, HALAL, BRC, and FSSC 22000 standards.
              </p>
            </div>
          </div>

          <div class="col-12 col-md-4">
            <div class="cg-pillar-item h-100">
              <span class="cg-pillar-num">02</span>
              <h3 class="cg-pillar-title mt-2">Packaging Design &amp; Formats</h3>
              <p class="cg-pillar-desc mb-0">
                Complete support for aluminum cans, PET bottles, and glass bottles with custom label artwork and
                export-ready carton specifications.
              </p>
            </div>
          </div>

          <div class="col-12 col-md-4">
            <div class="cg-pillar-item h-100">
              <span class="cg-pillar-num">03</span>
              <h3 class="cg-pillar-title mt-2">Production &amp; Export Logistics</h3>
              <p class="cg-pillar-desc mb-0">
                High-capacity automated filling lines at Tan Phu Trung Industrial Park, Ho Chi Minh City, ensuring
                consistent quality and on-time global delivery.
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.cg-service-title {
  position: relative;
  display: inline-block;
  color: #05733b;
  font-size: clamp(1.75rem, 3.5vw, 4rem);
  font-weight: 700;
  line-height: 1.25;
  padding-bottom: 6px;
}

.cg-service-title-text {
  position: relative;
  z-index: 2;
}

.brush-stroke {
  position: absolute;
  left: 50%;
  bottom: 2px;
  width: 50%;
  height: 14px;
  color: #8cc540;
  z-index: 1;
  pointer-events: none;
  opacity: 0;
  clip-path: inset(0 100% 0 0);
  transform: translateX(-50%) rotate(-1.2deg);
  transition:
    clip-path 0.35s cubic-bezier(0.22, 1, 0.36, 1),
    opacity 0.2s ease;
}

.cg-service-title:hover .brush-stroke,
.cg-service-title.is-active .brush-stroke {
  opacity: 0.9;
  clip-path: inset(0 0% 0 0);
}

.cg-service-page {
  background-color: #ffffff;
  color: #1e3928;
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
  font-size: clamp(1.75rem, 3.5vw, 4rem);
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

.cg-highlight-panel {
  background-color: #f6faf4;
  border: 1px solid #dcead6;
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
