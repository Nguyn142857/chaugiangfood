<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import Header from './components/layout/Header.vue'
import Footer from './components/layout/Footer.vue'
import QaWidget from './components/layout/QaWidget.vue'
import BreadcrumbBar from './components/common/BreadcrumbBar.vue'
import { PRODUCT_LIST_ROUTE_NAMES } from './features/products/utils/categoryRoute'

const route = useRoute()
const isAdminRoute = computed(() => route.path.startsWith('/admin'))

// Key của trang: đổi key thì trang được tạo lại (có hiệu ứng chuyển trang).
// Trang sản phẩm và các trang danh mục dùng chung key để đổi danh mục không tải lại cả trang.
const pageKey = computed(() => {
  if (isAdminRoute.value) return 'admin-console'
  if ((PRODUCT_LIST_ROUTE_NAMES as readonly unknown[]).includes(route.name)) return 'product-list'
  return route.fullPath
})
</script>

<template>
  <Header v-if="!isAdminRoute" />
  <BreadcrumbBar v-if="!isAdminRoute" />
  <main>
    <router-view v-slot="{ Component }">
      <Transition name="page" mode="out-in">
        <component :is="Component" :key="pageKey" />
      </Transition>
    </router-view>
  </main>
  <template v-if="!isAdminRoute">
    <Footer />
    <QaWidget />
  </template>
</template>