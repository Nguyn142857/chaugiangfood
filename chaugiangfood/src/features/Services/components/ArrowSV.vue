<script setup lang="ts">
import Arrowss from "../../../assets/services/arrow.png"
import bannerservice from "../../../assets/services/service6.png"
import CategoryBanner from "../../../assets/services/service5.png"
</script>

<template>
  <section class="cg-packaging-section py-4">
    <div class="container">
      <!-- Hàng 1: Quy trình ngang nằm bên ngoài khung xanh -->
      <div class="cg-process-row d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3 px-2">
        <span class="cg-step-title">Brand development</span>
        <img loading="lazy" decoding="async" :src="Arrowss" alt="arrow" class="cg-step-arrow" />

        <span class="cg-step-title">Production</span>
        <img loading="lazy" decoding="async" :src="Arrowss" alt="arrow" class="cg-step-arrow" />

        <span class="cg-step-title">Labeling</span>
        <img loading="lazy" decoding="async" :src="Arrowss" alt="arrow" class="cg-step-arrow" />

        <span class="cg-step-title">Packaging</span>
        <img loading="lazy" decoding="async" :src="Arrowss" alt="arrow" class="cg-step-arrow" />
      </div>

      <!-- Hàng 2: Khung xanh đậm bo góc -->
      <div class="cg-green-card p-4 p-lg-5">
        <div class="row g-4 align-items-end">
          <!-- Cột 1: Lon nhôm -->
          <div class="col-12 col-md-4 col-lg-3 d-flex flex-column align-items-center text-center">
            <ul class="cg-size-list list-unstyled mb-3">
              <li>250 sleek can</li>
              <li>330 sleek can</li>
              <li>330 standard can</li>
              <li>355 sleek can</li>
              <li>355 standard</li>
              <li>500ml sleek</li>
            </ul>
            <div class="cg-pill-badge">ALUMNIUM CAN</div>
          </div>

          <!-- Cột 2: Chai PET -->
          <div class="col-12 col-md-4 col-lg-3 d-flex flex-column align-items-center text-center">
            <ul class="cg-size-list list-unstyled mb-3">
              <li>150ml</li>
              <li>250ml</li>
              <li>320ml</li>
              <li>330ml</li>
              <li>350ml</li>
              <li>500ml</li>
            </ul>
            <div class="cg-pill-badge">PET BOTTLE</div>
          </div>

          <!-- Cột 3: Ảnh các mẫu lon & chai -->
          <div class="col-12 col-md-4 col-lg-6 text-center">
            <img loading="lazy" decoding="async"
              :src="bannerservice"
              alt="Aluminium Can and PET Bottle Packaging"
              class="img-fluid cg-pack-illustration"
            />
          </div>
        </div>
      </div>

      <!-- Hàng 3: Ảnh service5.png bên dưới -->
      <div class="mt-4 text-center">
        <img loading="lazy" decoding="async"
          :src="CategoryBanner"
          alt="Category Banner"
          class="img-fluid w-100 rounded-4 cg-category-banner"
        />
      </div>
    </div>
  </section>
</template>

<style scoped>
/* Hàng chữ + mũi tên phía trên */
.cg-step-title {
  color: #05733b;
  font-size: clamp(1.1rem, 1.8vw, 1.55rem);
  font-weight: 500;
  white-space: nowrap;
}

.cg-step-arrow {
  width: clamp(32px, 4vw, 52px);
  height: auto;
  object-fit: contain;
}

/* Khung nền xanh lá đậm bo tròn 4 góc */
.cg-green-card {
  background-color: #05733b;
  border-radius: 26px;
  color: #ffffff;
}

/* Danh sách kích thước căn giữa */
.cg-size-list li {
  font-size: clamp(1rem, 1.3vw, 1.2rem);
  font-weight: 400;
  line-height: 2;
  color: #ffffff;
}

/* Nút bo tròn màu xanh cốm ở đáy 2 cột chữ */
.cg-pill-badge {
  background-color: #8cc540;
  color: #ffffff;
  font-size: 0.95rem;
  font-weight: 500;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  padding: 10px 32px;
  border-radius: 999px;
  min-width: 210px;
  text-align: center;
}

/* Ảnh minh họa bên phải */
.cg-pack-illustration {
  max-height: 310px;
  width: auto;
  object-fit: contain;
}

.cg-category-banner {
  object-fit: cover;
}

@media (max-width: 767.98px) {
  .cg-process-row {
    justify-content: center !important;
    gap: 10px !important;
  }

  .cg-pill-badge {
    width: 100%;
    max-width: 240px;
  }
}
</style>