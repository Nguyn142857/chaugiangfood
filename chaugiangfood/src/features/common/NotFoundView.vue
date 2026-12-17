<script setup lang="ts">
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { seoContent } from '../../seo/content'
import type { LanguageCode } from '../../i18n'

const { t, locale } = useI18n()
const text = computed(() => seoContent[locale.value as LanguageCode]['not-found']!)
</script>

<template>
  <section class="not-found">
    <p class="not-found-code">404</p>
    <h1>{{ text.title }}</h1>
    <p class="not-found-text">{{ text.description }}</p>
    <div class="not-found-actions">
      <router-link to="/" class="not-found-button">{{ t('breadcrumb.home') }}</router-link>
      <router-link to="/products" class="not-found-button outline">{{ t('breadcrumb.products') }}</router-link>
    </div>
  </section>
</template>

<style scoped>
.not-found {
  min-height: 60vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
  padding: 80px 20px;
}

.not-found-code {
  font-size: clamp(72px, 12vw, 140px);
  font-weight: 800;
  line-height: 1;
  margin: 0;
  color: #05733b;
}

.not-found h1 {
  margin: 16px 0 8px;
  font-size: clamp(24px, 3vw, 34px);
}

.not-found-text {
  max-width: 520px;
  color: #555;
}

.not-found-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
  justify-content: center;
  margin-top: 24px;
}

.not-found-button {
  padding: 12px 28px;
  border-radius: 999px;
  background: #05733b;
  border: 2px solid #05733b;
  color: #fff;
  font-weight: 600;
  text-decoration: none;
}

.not-found-button.outline {
  background: transparent;
  color: #05733b;
}
</style>
