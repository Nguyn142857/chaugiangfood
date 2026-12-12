<script setup lang="ts">
import ContactBackground from '../../home/components/ContactBackground.vue';
import { useI18n } from 'vue-i18n'

const { t } = useI18n()
</script>

<template>
  <section id="contact-section" class="py-4 pb-5">
    <div class="container">
      <div class="Catalog">
        <iframe
          src="https://heyzine.com/flip-book/de91f528c2.html"
          :title="t('breadcrumb.catalog')"
          allowfullscreen
          loading="lazy"
        ></iframe>
      </div>
    </div>
  </section>
  <ContactBackground/>
</template>

<style scoped>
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
  .Catalog {
    aspect-ratio: 4 / 3;
    min-height: 400px;
  }
}
</style>