<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { breadcrumbState } from '../../utils/breadcrumbState'

const route = useRoute()
const { t } = useI18n()

const routeLabels: Record<string, string> = {
  catalog: 'breadcrumb.catalog',
  about: 'breadcrumb.about',
  'who-we-are': 'breadcrumb.who',
  'our-factory': 'breadcrumb.factory',
  'company-profile': 'breadcrumb.profile',
  products: 'breadcrumb.products',
  products2: 'breadcrumb.products',
  'product-detail': 'breadcrumb.product',
  'product-detail2': 'breadcrumb.product',
  certificate: 'breadcrumb.certificates',
  'beverage-products-development': 'breadcrumb.development',
  'beverage-packaging-design': 'breadcrumb.packaging',
  'beverage-private-label': 'breadcrumb.privateLabel',
  blog: 'breadcrumb.blog',
  'news-detail': 'breadcrumb.details',
  'legacy-news-detail': 'breadcrumb.details',
  contact: 'breadcrumb.contact',
  recruitment: 'breadcrumb.recruitment'
}

function routeLabel() {
  const key = routeLabels[String(route.name || '')]
  return key ? t(key) : String(route.meta.breadcrumb || '')
}

interface BreadcrumbParent {
  label: string
  to: string
}

const breadcrumbItems = computed(() => {
  const meta = route.meta as {
    breadcrumb?: string
    breadcrumbParents?: BreadcrumbParent[]
    breadcrumbSection?: boolean
  }

  if (!meta.breadcrumb || route.name === 'home') return []

  if (meta.breadcrumbSection) {
    const sectionItem = {
      label: routeLabel(),
      to: route.path.startsWith('/home/blog')
        ? '/home/blog'
        : route.path.startsWith('/products')
          ? route.path
          : route.fullPath
    }
    const currentLabel = breadcrumbState.currentLabel

    return [
      { label: t('breadcrumb.home'), to: '/' },
      sectionItem,
      ...(currentLabel && currentLabel !== meta.breadcrumb
        ? [{ label: currentLabel, to: route.fullPath }]
        : [])
    ]
  }

  const dynamicParents = breadcrumbState.categoryLabel && breadcrumbState.categoryTo
    ? [{ label: breadcrumbState.categoryLabel, to: breadcrumbState.categoryTo }]
    : []

  return [
    { label: t('breadcrumb.home'), to: '/' },
    ...(meta.breadcrumbParents || []),
    ...dynamicParents,
    { label: breadcrumbState.currentLabel || routeLabel(), to: route.fullPath }
  ]
})
</script>

<template>
  <nav v-if="breadcrumbItems.length" class="breadcrumbs" aria-label="Điều hướng">
    <div class="breadcrumbs-inner">
      <template v-for="(item, index) in breadcrumbItems" :key="item.to">
        <router-link v-if="index < breadcrumbItems.length - 1" :to="item.to">
          <i v-if="index === 0" class="fa-solid fa-house" aria-hidden="true"></i>
          <span>{{ item.label }}</span>
        </router-link>
        <span v-else aria-current="page">{{ item.label }}</span>
        <span v-if="index < breadcrumbItems.length - 1" class="breadcrumbs-separator" aria-hidden="true">/</span>
      </template>
    </div>
  </nav>
</template>

<style scoped>
.breadcrumbs {
  width: 100%;
  padding: 14px 0;
  background: #fff;
  color: #657269;
  font-size: 0.86rem;
  font-weight: 600;
  letter-spacing: 0.03em;
  text-align: left;
}

.breadcrumbs-inner {
  width: min(1920px, calc(100% - 32px));
  margin: 0 auto;
}

.breadcrumbs a {
  color: #08733c;
  text-decoration: none;
  transition: color 0.2s ease;
}

.breadcrumbs a:hover {
  color: #8cc540;
}

.breadcrumbs-separator {
  margin: 0 10px;
  color: #a7b3a9;
}
</style>
