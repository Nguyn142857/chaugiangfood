<script setup lang="ts">
import Header from './components/features/Header.vue'
import Footer from './components/features/Footer.vue'
import QaWidget from './components/features/QaWidget.vue'
</script>

<template>
  <Header />
  <main>
    <router-view />
  </main>
  <Footer />
  <QaWidget />
</template>