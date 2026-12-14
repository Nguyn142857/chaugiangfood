<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import Header from './components/layout/Header.vue'
import Footer from './components/layout/Footer.vue'
import QaWidget from './components/layout/QaWidget.vue'
import BreadcrumbBar from './components/common/BreadcrumbBar.vue'

const route = useRoute()
const isAdminRoute = computed(() => route.path.startsWith('/admin'))
</script>

<template>
  <Header v-if="!isAdminRoute" />
  <BreadcrumbBar v-if="!isAdminRoute" />
  <main>
    <router-view v-slot="{ Component }">
      <Transition name="page" mode="out-in">
        <component :is="Component" :key="isAdminRoute ? 'admin-console' : route.fullPath" />
      </Transition>
    </router-view>
  </main>
  <template v-if="!isAdminRoute">
    <Footer />
    <QaWidget />
  </template>
</template>