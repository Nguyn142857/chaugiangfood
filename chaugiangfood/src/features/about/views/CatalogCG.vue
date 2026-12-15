<script setup lang="ts">
import { useI18n } from 'vue-i18n'
import brochure from '../../../assets/CG BROCHURE 2026.pdf'

const { t } = useI18n()
</script>

<template>
  <section id="contact-section" class="py-4 pb-5">
    <div class="container">
      <!-- Thanh nút thao tác phía trên -->
      <div class="catalog-actions d-flex justify-content-end gap-2 mb-3">
        <a
          :href="brochure"
          target="_blank"
          rel="noopener noreferrer"
          class="btn-brochure"
        >
          <i class="bi bi-file-earmark-pdf"></i>
          Mở Brochure (PDF)
        </a>
        <a
          :href="brochure"
          download="CG-BROCHURE-2026.pdf"
          class="btn-brochure btn-brochure--outline"
        >
          <i class="bi bi-download"></i>
          Tải xuống
        </a>
      </div>

      <!-- Khung Flipbook -->
      <div class="Catalog">
        <iframe
          src="https://heyzine.com/flip-book/de91f528c2.html"
          title="Chau Giang Food Product Catalog"
          allowfullscreen
          loading="lazy"
        ></iframe>
      </div>
    </div>
  </section>
</template>

<style scoped>
.btn-brochure {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 10px 20px;
  background-color: #05733b;
  color: #ffffff;
  font-weight: 600;
  font-size: 0.95rem;
  border-radius: 10px;
  text-decoration: none;
  border: 1.5px solid #05733b;
  box-shadow: 0 4px 12px rgba(5, 115, 59, 0.18);
  transition: all 0.2s ease;
}

.btn-brochure:hover {
  background-color: #04592d;
  border-color: #04592d;
  color: #ffffff;
  transform: translateY(-1px);
}

.btn-brochure--outline {
  background-color: #ffffff;
  color: #05733b;
  box-shadow: none;
}

.btn-brochure--outline:hover {
  background-color: rgba(5, 115, 59, 0.08);
  color: #04592d;
}

.Catalog {
  width: 100%;
  max-width: 1920px;
  aspect-ratio: 16 / 9;
  min-height: 960px;
  margin: 0 auto;
  border-radius: 14px;
  overflow: hidden;
  box-shadow: 0 12px 28px rgba(5, 115, 59, 0.14);
}

.Catalog iframe {
  width: 100%;
  height: 100%;
  border: 0;
  display: block;
}

@media (max-width: 767.98px) {
  .catalog-actions {
    justify-content: center !important;
    flex-wrap: wrap;
  }

  .Catalog {
    aspect-ratio: 4 / 3;
    min-height: 400px;
  }
}
</style>