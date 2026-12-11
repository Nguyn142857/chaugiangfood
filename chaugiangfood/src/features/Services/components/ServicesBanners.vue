<script setup lang="ts">
import bannerBg from '../../../assets/services/service3.png'
</script>

<template>
  <section class="cg-overlay-banner">
    <!-- Ảnh làm nền -->
    <img
      :src="bannerBg"
      alt="Chau Giang Food Banner"
      class="cg-banner-bg"
    />

    <!-- Lớp phủ tối nhẹ để chữ nổi rõ -->
    <div class="cg-banner-overlay" aria-hidden="true"></div>

    <!-- Nội dung chữ nằm đè lên trên ảnh -->
    <div class="container cg-banner-content">
      <div class="cg-banner-inner text-start">
        <span class="cg-banner-tag text-uppercase d-inline-block mb-3">
          OEM / ODM &amp; Private Label Solutions
        </span>

        <h1 class="cg-banner-title mb-3">
          Beverage Private Label &amp;
          <span class="cg-brush-wrap is-active">
            <span class="cg-brush-text">Custom Packaging</span>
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
        </h1>

        <p class="cg-banner-desc mb-4">
          From exclusive R&amp;D beverage formulations to export-ready aluminum cans and PET bottles,
          Chau Giang Food turns your brand vision into market-leading products.
        </p>

        <div class="d-flex flex-wrap gap-3">
          <router-link to="/contact" class="btn cg-banner-btn-primary px-4 py-2 fw-semibold">
            Request Free Consultation
          </router-link>
          <router-link to="/catalog" class="btn cg-banner-btn-outline px-4 py-2 fw-semibold">
            View Catalog
          </router-link>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.cg-overlay-banner {
  position: relative;
  width: 100%;
  min-height: clamp(440px, 56vh, 640px);
  display: flex;
  align-items: center;
  overflow: hidden;
  background-color: #0e2d1d;
}

/* Lớp 1: Ảnh nền */
.cg-banner-bg {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center;
  z-index: 1;
}

/* Lớp 2: Gradient phủ tối giúp chữ trắng luôn dễ đọc */
.cg-banner-overlay {
  position: absolute;
  inset: 0;
  z-index: 2;
  background: linear-gradient(
    90deg,
    rgba(10, 46, 27, 0.85) 0%,
    rgba(10, 46, 27, 0.62) 55%,
    rgba(10, 46, 27, 0.28) 100%
  );
}

/* Lớp 3: Chữ nằm trên ảnh */
.cg-banner-content {
  position: relative;
  z-index: 3;
  padding-top: 3.5rem;
  padding-bottom: 3.5rem;
}

.cg-banner-inner {
  max-width: 680px;
}

.cg-banner-tag {
  background-color: rgba(140, 197, 64, 0.22);
  border: 1px solid rgba(140, 197, 64, 0.55);
  color: #b8ea74;
  font-size: 0.78rem;
  font-weight: 700;
  letter-spacing: 0.08em;
  padding: 6px 14px;
  border-radius: 999px;
}

.cg-banner-title {
  color: #ffffff;
  font-size: clamp(1.9rem, 3.5vw, 3rem);
  font-weight: 800;
  line-height: 1.2;
}

.cg-brush-wrap {
  position: relative;
  display: inline-block;
  padding-bottom: 4px;
}

.cg-brush-text {
  position: relative;
  z-index: 2;
  color: #b8ea74;
}

.brush-stroke {
  position: absolute;
  left: 0;
  bottom: 2px;
  width: 100%;
  height: 11px;
  color: #8cc540;
  z-index: 1;
  pointer-events: none;
  opacity: 0;
  clip-path: inset(0 100% 0 0);
  transform: rotate(-1.2deg);
  transition:
    clip-path 0.35s cubic-bezier(0.22, 1, 0.36, 1),
    opacity 0.2s ease;
}

.cg-brush-wrap.is-active .brush-stroke,
.cg-brush-wrap:hover .brush-stroke {
  opacity: 0.85;
  clip-path: inset(0 0% 0 0);
}

.cg-banner-desc {
  color: rgba(255, 255, 255, 0.9);
  font-size: clamp(0.98rem, 1.3vw, 1.1rem);
  line-height: 1.7;
}

.cg-banner-btn-primary {
  background-color: #8cc540;
  color: #0c351f;
  border: none;
  border-radius: 8px;
  transition: background-color 0.2s ease, transform 0.2s ease;
}

.cg-banner-btn-primary:hover {
  background-color: #9ed455;
  color: #0c351f;
  transform: translateY(-2px);
}

.cg-banner-btn-outline {
  background-color: rgba(255, 255, 255, 0.12);
  color: #ffffff;
  border: 1.5px solid rgba(255, 255, 255, 0.75);
  border-radius: 8px;
  backdrop-filter: blur(4px);
  transition: background-color 0.2s ease, color 0.2s ease;
}

.cg-banner-btn-outline:hover {
  background-color: #ffffff;
  color: #05733b;
}

@media (max-width: 767.98px) {
  .cg-overlay-banner {
    min-height: 420px;
  }

  .cg-banner-overlay {
    background: rgba(10, 46, 27, 0.76);
  }
}
</style>