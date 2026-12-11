<script setup lang="ts">
import { onMounted, onUnmounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import CGlogo from '../../assets/logo.png'
import LanguageDropdown from './LanguageDropdown.vue'

const router = useRouter()
const route = useRoute()
const { t } = useI18n()

const openDropdown = ref<'about' | 'products' | 'services' | null>(null)
const categories = ref<{ id: number; name: string }[]>([])
const categoryError = ref('')
const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
let categoryController: AbortController | null = null

const packagingOptions = [
  'Aluminum Can',
  'Slim Can',
  'Sleek Can',
  'PET Bottle',
  'Glass Bottle',
  'PP Bottle'
]

const volumeOptions = [
  '180ml',
  '240ml',
  '250ml',
  '320ml',
  '330ml',
  '500ml',
  '1000ml'
]

const searchFilters = reactive({
  packaging: '',
  volume: '',
  keyword: ''
})

watch(
  () => route.query,
  (query) => {
    searchFilters.keyword = typeof query.search === 'string' ? query.search : ''
    searchFilters.packaging = typeof query.packaging === 'string' ? query.packaging : ''
    searchFilters.volume = typeof query.volume === 'string' ? query.volume : ''
  },
  { immediate: true }
)

watch(
  () => route.fullPath,
  () => {
    openDropdown.value = null
  }
)

function toggleDropdown(menu: 'about' | 'products' | 'services') {
  openDropdown.value = openDropdown.value === menu ? null : menu
}

function handleOutsideClick(event: MouseEvent) {
  const target = event.target as HTMLElement | null
  if (!target?.closest('.dropdown')) {
    openDropdown.value = null
  }
}

function submitSearch() {
  const query: Record<string, string> = {}
  const keyword = searchFilters.keyword.trim()

  if (keyword) query.search = keyword
  if (searchFilters.packaging) query.packaging = searchFilters.packaging
  if (searchFilters.volume) query.volume = searchFilters.volume

  router.push({ path: '/products', query })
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
  document.addEventListener('click', handleOutsideClick)
})

onUnmounted(() => {
  categoryController?.abort()
  document.removeEventListener('click', handleOutsideClick)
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

      <!-- Mobile actions: Language + Hover Search Filter -->
      <div class="cg-header-actions d-lg-none">
        <language-dropdown />
        <div class="cg-search-wrapper">
          <button type="button" class="cg-search-button" aria-label="Search">
            <i class="bi bi-search"></i>
          </button>

          <div class="cg-search-popover">
            <form @submit.prevent="submitSearch">
              <!-- <div class="row g-2 mb-2">
                <div class="col-12 col-sm-6">
                  <div class="cg-select-wrap">
                    <select v-model="searchFilters.packaging" class="cg-filter-control cg-filter-select"
                      aria-label="Choose packaging" @change="submitSearch">
                      <option value="">Choose packaging</option>
                      <option v-for="item in packagingOptions" :key="item" :value="item">
                        {{ item }}
                      </option>
                    </select>
                    <i class="bi bi-chevron-down cg-select-icon" aria-hidden="true"></i>
                  </div>
                </div>

                <div class="col-12 col-sm-6">
                  <div class="cg-select-wrap">
                    <select v-model="searchFilters.volume" class="cg-filter-control cg-filter-select"
                      aria-label="Choose volume" @change="submitSearch">
                      <option value="">Choose volume</option>
                      <option v-for="item in volumeOptions" :key="item" :value="item">
                        {{ item }}
                      </option>
                    </select>
                    <i class="bi bi-chevron-down cg-select-icon" aria-hidden="true"></i>
                  </div>
                </div>
              </div> -->

              <div class="cg-search-bar">
                <input v-model="searchFilters.keyword" type="search" class="cg-filter-control cg-search-input"
                  placeholder="Search for products" :aria-label="t('search.label')">
                <button type="submit" class="cg-search-submit" :aria-label="t('search.submit')">
                  <i class="bi bi-search"></i>
                </button>
              </div>
            </form>
          </div>
        </div>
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
          <li class="nav-item dropdown cg-nav-dropdown">
            <div class="d-flex align-items-center">
              <router-link class="nav-link text-nowrap py-2" :class="{ active: route.path.startsWith('/about') }"
                to="/about">
                {{ t('nav.about') }}
              </router-link>
              <button type="button" class="nav-link dropdown-toggle dropdown-toggle-split py-2 px-1 cg-dropdown-arrow"
                :aria-expanded="openDropdown === 'about'" aria-label="Toggle About menu"
                @click.stop="toggleDropdown('about')"></button>
            </div>

            <div class="dropdown-menu cg-fit-dropdown" :class="{ show: openDropdown === 'about' }">
              <ul class="cg-fit-grid cg-cols-1">
                <li>
                  <router-link class="cg-fit-link" to="/who-we-are">
                    WHO WE ARE?
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/company-profile">
                    COMPANY PROFILE
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/catalog">
                    CATALOG
                  </router-link>
                </li>
              </ul>
            </div>
          </li>

          <!-- Dropdown Products -->
          <li class="nav-item dropdown cg-nav-dropdown">
            <div class="d-flex align-items-center">
              <router-link class="nav-link text-nowrap py-2" :class="{ active: route.path.startsWith('/products') }"
                to="/products">
                {{ t('nav.products') }}
              </router-link>
              <button type="button" class="nav-link dropdown-toggle dropdown-toggle-split py-2 px-1 cg-dropdown-arrow"
                :aria-expanded="openDropdown === 'products'" aria-label="Toggle product categories"
                @click.stop="toggleDropdown('products')"></button>
            </div>

            <div class="dropdown-menu cg-fit-dropdown cg-products-panel" :class="{ show: openDropdown === 'products' }">
              <ul v-if="categories.length" class="cg-fit-grid cg-cols-3">
                <li v-for="category in categories" :key="category.id">
                  <router-link class="cg-fit-link"
                    :to="{ path: '/products', query: { categoryId: String(category.id) } }">
                    {{ category.name }}
                  </router-link>
                </li>
              </ul>
              <p v-else-if="categoryError" class="cg-category-error mb-0" role="status">
                {{ categoryError }}
              </p>
              <p v-else class="mb-0 text-muted small text-nowrap">
                Chưa có danh mục sản phẩm.
              </p>
            </div>
          </li>

          <!-- Dropdown Services -->
          <li class="nav-item dropdown cg-nav-dropdown">
            <div class="d-flex align-items-center">
              <router-link class="nav-link text-nowrap py-2"
                :class="{ active: route.path.startsWith('/services') || route.path.startsWith('/service/') }"
                to="/service/beverage-products-development">
                {{ t('nav.services') }}
              </router-link>
              <button type="button" class="nav-link dropdown-toggle dropdown-toggle-split py-2 px-1 cg-dropdown-arrow"
                :aria-expanded="openDropdown === 'services'" aria-label="Toggle Services menu"
                @click.stop="toggleDropdown('services')"></button>
            </div>

            <div class="dropdown-menu cg-fit-dropdown" :class="{ show: openDropdown === 'services' }">
              <ul class="cg-fit-grid cg-cols-1">
                <li>
                  <router-link class="cg-fit-link" to="/service/beverage-products-development">
                    BEVERAGE PRODUCTS DEVELOPMENT
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/service/beverage-packaging-design">
                    BEVERAGE PACKAGING DESIGN
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/service/beverage-private-label">
                    BEVERAGE PRIVATE LABEL
                  </router-link>
                </li>
              </ul>
            </div>
          </li>

          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/certificate">
              {{ t('nav.certificate') }}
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

          <!-- Desktop actions: Hover Search Filter + Language -->
          <li class="nav-item">
            <div class="cg-header-actions d-none d-lg-flex">
              <div class="cg-search-wrapper">
                <button type="button" class="cg-search-button" aria-label="Search">
                  <i class="bi bi-search"></i>
                </button>

                <div class="cg-search-popover">
                  <form @submit.prevent="submitSearch">
                    <!-- <div class="row g-2 mb-2">
                      <div class="col-6">
                        <div class="cg-select-wrap">
                          <select v-model="searchFilters.packaging" class="cg-filter-control cg-filter-select"
                            aria-label="Choose packaging" @change="submitSearch">
                            <option value="">Choose packaging</option>
                            <option v-for="item in packagingOptions" :key="item" :value="item">
                              {{ item }}
                            </option>
                          </select>
                          <i class="bi bi-chevron-down cg-select-icon" aria-hidden="true"></i>
                        </div>
                      </div>

                      <div class="col-6">
                        <div class="cg-select-wrap">
                          <select v-model="searchFilters.volume" class="cg-filter-control cg-filter-select"
                            aria-label="Choose volume" @change="submitSearch">
                            <option value="">Choose volume</option>
                            <option v-for="item in volumeOptions" :key="item" :value="item">
                              {{ item }}
                            </option>
                          </select>
                          <i class="bi bi-chevron-down cg-select-icon" aria-hidden="true"></i>
                        </div>
                      </div>
                    </div> -->

                    <div class="cg-search-bar">
                      <input v-model="searchFilters.keyword" type="search" class="cg-filter-control cg-search-input"
                        placeholder="Search for products" :aria-label="t('search.label')">
                      <button type="submit" class="cg-search-submit" :aria-label="t('search.submit')">
                        <i class="bi bi-search"></i>
                      </button>
                    </div>
                  </form>
                </div>
              </div>

              <language-dropdown />
            </div>
          </li>
        </ul>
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

/* Dropdown co vừa khít nội dung cho tất cả menu */
.cg-nav-dropdown {
  position: relative;
}

.cg-fit-dropdown {
  left: 0;
  top: 100%;
  width: max-content;
  min-width: unset;
  max-width: calc(100vw - 32px);
  margin-top: 0;
  padding: 20px 26px;
  border: 0;
  border-top: 2px solid #8cc540;
  border-radius: 0 0 8px 8px;
  background: #ffffff;
  box-shadow: 0 14px 28px rgba(0, 0, 0, 0.09);
  opacity: 0;
  transform: translateY(-6px);
  transition: opacity 0.2s ease, transform 0.2s ease;
}

.cg-products-panel {
  left: 50%;
  transform: translate(-50%, -6px);
}

.cg-fit-dropdown.show {
  display: block;
  opacity: 1;
  transform: translateY(0);
}

.cg-products-panel.show {
  transform: translate(-50%, 0);
}

.cg-fit-grid {
  list-style: none;
  margin: 0;
  padding: 0;
  display: grid;
  row-gap: 14px;
}

.cg-cols-1 {
  grid-template-columns: max-content;
}

.cg-cols-3 {
  grid-template-columns: repeat(3, max-content);
  column-gap: 40px;
}

.cg-fit-link {
  display: inline-block;
  color: #555a57;
  font-size: 0.84rem;
  font-weight: 500;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  text-decoration: none;
  white-space: nowrap;
  transition: color 0.18s ease, transform 0.18s ease;
}

.cg-fit-link:hover,
.cg-fit-link:focus,
.cg-fit-link.router-link-exact-active {
  color: #05733b;
  transform: translateX(4px);
}

@media (min-width: 992px) {
  .cg-nav-dropdown:hover .cg-fit-dropdown {
    display: block;
    opacity: 1;
    transform: translateY(0);
  }

  .cg-nav-dropdown:hover .cg-products-panel {
    transform: translate(-50%, 0);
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

/* Search hover wrapper & popover */
.cg-search-wrapper {
  position: relative;
  display: inline-flex;
  align-items: center;
}

.cg-search-wrapper::after {
  content: '';
  position: absolute;
  left: 0;
  right: 0;
  top: 100%;
  height: 14px;
}

.cg-search-button {
  width: 38px;
  height: 38px;
  border: 0;
  border-radius: 50%;
  background: transparent;
  color: #05733b;
  font-size: 1.15rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  transition: color 0.2s ease, transform 0.2s ease;
}

.cg-search-button:hover {
  color: #8cc540;
  transform: scale(1.08);
}

.cg-search-popover {
  position: absolute;
  right: 0;
  top: calc(100% + 12px);
  width: min(560px, calc(100vw - 32px));
  padding: 6px;
  border: none;
  border-radius: 20px;
  background: transparent;
  box-shadow: none;
  opacity: 0;
  visibility: hidden;
  transform: translateY(-6px);
  pointer-events: none;
  transition:
    opacity 0.2s ease,
    transform 0.2s ease,
    visibility 0.2s ease;
  z-index: 1050;
}

.cg-search-wrapper:hover .cg-search-popover,
.cg-search-wrapper:focus-within .cg-search-popover {
  opacity: 1;
  visibility: visible;
  transform: translateY(0);
  pointer-events: auto;
}

.cg-select-wrap {
  position: relative;
  width: 100%;
}

.cg-filter-control {
  width: 100%;
  height: 44px;
  padding: 0 18px;
  border: 1px solid #d4d7d5;
  border-radius: 999px;
  background-color: #ffffff;
  color: #3f4a44;
  font-size: 0.9rem;
  outline: none;
  box-shadow: 0 6px 18px rgba(21, 67, 38, 0.08);
  transition: border-color 0.2s ease;
}

.cg-filter-control:focus {
  border-color: #05733b;
}

.cg-filter-select {
  appearance: none;
  -webkit-appearance: none;
  padding-right: 36px;
  cursor: pointer;
}

.cg-filter-select:has(option[value=""]:checked) {
  color: #9aa09d;
}

.cg-select-icon {
  position: absolute;
  right: 14px;
  top: 50%;
  transform: translateY(-50%);
  color: #2f3532;
  font-size: 0.8rem;
  pointer-events: none;
}

.cg-search-bar {
  position: relative;
  display: flex;
  align-items: center;
  width: 100%;
}

.cg-search-input {
  padding-right: 48px;
}

.cg-search-input::placeholder {
  color: #9aa09d;
}

.cg-search-submit {
  position: absolute;
  right: 6px;
  top: 4px;
  bottom: 4px;
  width: 36px;
  border: 0;
  border-radius: 50%;
  background: transparent;
  color: #05733b;
  font-size: 1rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: color 0.2s ease, transform 0.2s ease;
}

.cg-search-submit:hover {
  color: #8cc540;
  transform: scale(1.08);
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

  .cg-fit-dropdown,
  .cg-products-panel {
    position: static;
    width: 100%;
    transform: none !important;
    box-shadow: none;
    border-top: 0;
    border-radius: 0;
    padding: 10px 18px;
    background: #f8fbf6;
    opacity: 1;
  }

  .cg-cols-3 {
    grid-template-columns: 1fr;
    row-gap: 10px;
  }

  .cg-fit-link {
    white-space: normal;
  }
}
</style>