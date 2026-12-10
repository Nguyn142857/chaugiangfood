<script setup lang="ts">
import { onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import CGlogo from '../../assets/logo.png'
import LanguageDropdown from './LanguageDropdown.vue'

const router = useRouter()
const route = useRoute()
const { t } = useI18n()
const searchOpen = ref(false)
const searchText = ref('')
const categories = ref<{ id: number; name: string }[]>([])
const categoryError = ref('')
const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
let categoryController: AbortController | null = null

watch(
  () => route.query.search,
  (value) => {
    searchText.value = typeof value === 'string' ? value : ''
  },
  { immediate: true }
)

function submitSearch() {
  const keyword = searchText.value.trim()
  searchOpen.value = false
  router.push(keyword
    ? { path: '/products', query: { search: keyword } }
    : { path: '/products' })
}

async function loadCategories() {
  const controller = new AbortController()
  categoryController = controller

  try {
    const response = await fetch(`${apiBaseUrl}/api/categories`, { signal: controller.signal })
    if (!response.ok) {
      throw new Error(`Không thể tải danh mục (HTTP ${response.status}).`)
    }
    categories.value = (await response.json()) as { id: number; name: string }[]
  } catch (requestError) {
    if (requestError instanceof DOMException && requestError.name === 'AbortError') return
    categoryError.value = requestError instanceof Error
      ? requestError.message
      : 'Đã xảy ra lỗi khi tải danh mục sản phẩm.'
  }
}

onMounted(() => {
  void loadCategories()
})

onUnmounted(() => {
  categoryController?.abort()
})
</script>

<template>
  <nav class="navbar navbar-expand-lg py-3 custom-navbar">
    <div class="container cg-header-inner position-relative">
      <router-link class="navbar-brand d-lg-block d-none m-0 p-0" to="/">
        <img :src="CGlogo" class="cg-brand-logo" alt="Chau Giang Food Logo">
      </router-link>

      <router-link class="navbar-brand d-lg-none m-0 p-0" to="/">
        <img :src="CGlogo" class="cg-brand-mobile" alt="Chau Giang Food Logo">
      </router-link>

      <div class="cg-header-actions d-lg-none">
        <language-dropdown />
        <button type="button" class="cg-search-button" aria-label="Search" @click="searchOpen = !searchOpen">
          <i class="bi bi-search"></i>
        </button>
      </div>

      <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarSupportedContent"
        aria-controls="navbarSupportedContent" aria-expanded="false" aria-label="Toggle navigation">
        <span class="navbar-toggler-icon"></span>
      </button>

      <div class="collapse navbar-collapse" id="navbarSupportedContent">
        <ul class="navbar-nav cg-menu">
          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/">
              {{ t('nav.home') }}
            </router-link>
          </li>

          <!-- Dropdown About -->
          <li class="nav-item dropdown cg-about-dropdown">
            <div class="d-flex align-items-center">
              <router-link class="nav-link text-nowrap py-2" :class="{ active: route.path.startsWith('/about') }"
                to="/about">
                {{ t('nav.about') }}
              </router-link>
              <button type="button" class="nav-link dropdown-toggle dropdown-toggle-split py-2 px-1 cg-dropdown-arrow"
                data-bs-toggle="dropdown" aria-expanded="false" aria-label="Toggle About menu"></button>
            </div>

            <ul class="dropdown-menu cg-dropdown-menu">
              <li>
                <router-link class="dropdown-item cg-dropdown-item" to="/our-story">
                  OUR STORY
                </router-link>
              </li>
              <li>
                <router-link class="dropdown-item cg-dropdown-item" to="/our-factory">
                  OUR FACTORY
                </router-link>
              </li>
              <li>
                <router-link class="dropdown-item cg-dropdown-item" to="/company-profile">
                  COMPANY PROFILE
                </router-link>
              </li>
            </ul>
          </li>

          <li class="nav-item dropdown cg-products-dropdown">
            <div class="d-flex align-items-center">
              <router-link class="nav-link text-nowrap py-2" :class="{ active: route.path.startsWith('/products') }"
                to="/products">
                {{ t('nav.products') }}
              </router-link>
              <button type="button"
                class="nav-link dropdown-toggle dropdown-toggle-split py-2 px-1 cg-dropdown-arrow"
                data-bs-toggle="dropdown" aria-expanded="false" aria-label="Toggle product categories"></button>
            </div>
            <ul class="dropdown-menu cg-dropdown-menu">
              <li v-for="category in categories" :key="category.id">
                <router-link class="dropdown-item cg-dropdown-item"
                  :to="{ path: '/products', query: { categoryId: String(category.id) } }">
                  {{ category.name }}
                </router-link>
              </li>
              <li v-if="categoryError">
                <span class="dropdown-item-text cg-category-error" role="status">{{ categoryError }}</span>
              </li>
              <li v-else-if="!categories.length">
                <span class="dropdown-item-text">Chưa có danh mục sản phẩm.</span>
              </li>
            </ul>
          </li>

          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/certificate">
              {{ t('nav.certificate') }}
            </router-link>
          </li>

          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/services">

              {{ t('nav.services') }}
            </router-link>
          </li>

          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/home/blog">
              {{ t('nav.news') }}
            </router-link>
          </li>

          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/contact">
              {{ t('nav.contact') }}
            </router-link>
          </li>

          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/recruitment">
              {{ t('nav.recruitment') }}
            </router-link>
          </li>

          <li class="nav-item">
            <div class="cg-header-actions d-none d-lg-flex">
              <button type="button" class="cg-search-button" aria-label="Search" @click="searchOpen = !searchOpen">
                <i class="bi bi-search"></i>
              </button>
              <language-dropdown />
            </div>
          </li>
        </ul>
      </div>

      <div v-if="searchOpen" class="cg-search-popover">
        <form @submit.prevent="submitSearch">
          <input v-model="searchText" type="search" :placeholder="t('search.placeholder')"
            :aria-label="t('search.label')">
          <button type="submit" class="cg-search-submit" :aria-label="t('search.submit')">
            <i class="bi bi-arrow-right"></i>
          </button>
        </form>
      </div>
    </div>
  </nav>
</template>

<style scoped>
.custom-navbar {
  position: relative;
  z-index: 1030;
  min-height: 96px;
  background: #ffffff;
  border-bottom: 1px solid #e7eee4;
  box-shadow: 0 5px 20px rgba(21, 67, 38, 0.06);
}

.cg-header-inner {
  width: min(1920px, 100%);
  min-height: 96px;
  margin: 0 auto;
  display: flex;
  align-items: center;
  gap: 1.25rem;
}

.navbar-collapse {
  flex: 1 1 auto;
  min-width: 0;
}

.cg-brand-logo {
  height: 82px;
  width: auto;
  object-fit: contain;
}

.cg-menu {
  display: flex;
  align-items: center;
  justify-content: center;
  flex: 1;
  gap: clamp(0.25rem, 1vw, 1.1rem);
}

.custom-navbar .nav-link {
  position: relative;
  padding: 0.75rem 0.45rem !important;
  color: #405149;
  font-size: 0.82rem;
  font-weight: 600;
  letter-spacing: 0.04em;
  transition: color 0.2s ease;
}

.custom-navbar .nav-link::after {
  content: '';
  position: absolute;
  left: 0.45rem;
  right: 0.45rem;
  bottom: 0.35rem;
  height: 2px;
  border-radius: 999px;
  background: #8cc540;
  transform: scaleX(0);
  transition: transform 0.2s ease;
}

.custom-navbar .nav-link:hover,
.custom-navbar .nav-link.active,
.custom-navbar .nav-link.router-link-exact-active {
  color: #05733b !important;
}

.custom-navbar .nav-link:hover::after,
.custom-navbar .nav-link.active::after,
.custom-navbar .nav-link.router-link-exact-active::after {
  transform: scaleX(1);
}

/* Dropdown About */
.cg-dropdown-arrow {
  background: transparent;
  border: 0;
}

.cg-dropdown-arrow::after {
  display: inline-block !important;
  position: static !important;
  height: auto !important;
  background: transparent !important;
  transform: none !important;
  margin-left: 0.2rem;
  vertical-align: 0.15em;
}

.cg-dropdown-menu {
  min-width: 210px;
  margin-top: 0.35rem;
  padding: 0.45rem;
  border: 1px solid #dcead6;
  border-radius: 12px;
  background: #ffffff;
  box-shadow: 0 12px 28px rgba(21, 67, 38, 0.12);
}

.cg-dropdown-item {
  padding: 0.55rem 0.85rem;
  border-radius: 8px;
  color: #405149;
  font-size: 0.8rem;
  font-weight: 600;
  letter-spacing: 0.04em;
  transition: background-color 0.18s ease, color 0.18s ease;
}

.cg-dropdown-item:hover,
.cg-dropdown-item:focus,
.cg-dropdown-item.router-link-exact-active {
  background-color: rgba(140, 197, 64, 0.16);
  color: #05733b;
}

@media (min-width: 992px) {
  .cg-about-dropdown:hover .cg-dropdown-menu,
  .cg-products-dropdown:hover .cg-dropdown-menu {
    display: block;
    margin-top: 0;
  }
}

.cg-category-error {
  color: #a5342b;
  white-space: normal;
}

.cg-header-actions {
  display: flex;
  align-items: center;
  gap: 0.45rem;
  flex: 0 0 auto;
}

.cg-search-button {
  width: 38px;
  height: 38px;
  border: 0;
  border-radius: 50%;
  background: linear-gradient(135deg, #05733b, #8cc540);
  color: #ffffff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 12px rgba(5, 115, 59, 0.18);
}

.cg-search-popover {
  position: absolute;
  right: 0;
  top: calc(100% + 0.75rem);
  width: min(360px, calc(100vw - 32px));
  padding: 0.55rem;
  border: 1px solid #dfe8dc;
  border-radius: 12px;
  background: #ffffff;
  box-shadow: 0 12px 30px rgba(21, 67, 38, 0.16);
}

.cg-search-popover form {
  display: flex;
  align-items: center;
  gap: 0.45rem;
}

.cg-search-popover input {
  min-width: 0;
  flex: 1;
  height: 42px;
  border: 1px solid #d7e2d4;
  border-radius: 9px;
  padding: 0 0.75rem;
  outline: none;
}

.cg-search-popover input:focus {
  border-color: #8cc540;
  box-shadow: 0 0 0 3px rgba(140, 197, 64, 0.16);
}

.cg-search-submit {
  width: 42px;
  height: 42px;
  border: 0;
  border-radius: 9px;
  background: #05733b;
  color: #ffffff;
}

.navbar-toggler {
  border: 1px solid #dce7d8;
  box-shadow: none !important;
}

.navbar-toggler-icon {
  width: 1.25em;
  height: 1.25em;
}

@media (min-width: 992px) {
  .cg-header-inner {
    padding: 0 1.25rem;
  }
}

@media (min-width: 1400px) {
  .custom-navbar .nav-link {
    font-size: 0.9rem;
  }
}

@media (max-width: 991.98px) {
  .custom-navbar {
    min-height: 78px;
  }

  .cg-header-inner {
    min-height: 78px;
    flex-wrap: wrap;
  }

  .navbar-collapse {
    flex: 0 0 100%;
    order: 5;
  }

  .cg-brand-mobile {
    height: 64px;
  }

  .cg-header-actions {
    margin-left: auto;
  }

  .cg-menu {
    display: block;
    padding: 0.75rem 0 1rem;
  }

  .custom-navbar .nav-link {
    padding: 0.75rem 1rem !important;
  }

  .custom-navbar .nav-link::after {
    display: none;
  }

  .cg-dropdown-menu {
    border: 0;
    box-shadow: none;
    padding-left: 1.25rem;
    background: #f8fbf6;
  }
}
</style>