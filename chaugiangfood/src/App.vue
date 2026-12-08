<script setup lang="ts">
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import Header from './components/layout/Header.vue'
import Footer from './components/layout/Footer.vue'
import QaWidget from './components/layout/QaWidget.vue'

const route = useRoute()
const isAdminRoute = computed(() => route.path.startsWith('/admin'))
</script>

<template>
  <Header v-if="!isAdminRoute" />
  <main>
    <router-view />
  </main>
  <template v-if="!isAdminRoute">
    <Footer />
    <QaWidget />
  </template>
</template>