<script setup lang="ts">
import { onMounted, onUnmounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import CGlogo from '../../assets/logo.png'
import LanguageDropdown from './LanguageDropdown.vue'
import { getProductCategories } from '../../services/categories'
import { productCategoryRoute } from '../../features/products/utils/categoryRoute'

const router = useRouter()
const route = useRoute()
const { t, locale } = useI18n()

const openDropdown = ref<'about' | 'products' | 'services' | null>(null)
const mobileMenuOpen = ref(false)
const isScrolled = ref(false)
interface ProductCategory {
  id: number
  name: string
  nameEn?: string | null
  slug?: string | null
}

const categories = ref<ProductCategory[]>([])
const categoryError = ref('')
let categoryController: AbortController | null = null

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
    mobileMenuOpen.value = false
  }
)

watch(mobileMenuOpen, (isOpen) => {
  document.body.classList.toggle('cg-mobile-menu-open', isOpen)
})

function toggleDropdown(menu: 'about' | 'products' | 'services') {
  openDropdown.value = openDropdown.value === menu ? null : menu
}

function localizedCategoryName(category: ProductCategory) {
  return locale.value === 'en' ? category.nameEn?.trim() || category.name : category.name
}

function handleOutsideClick(event: MouseEvent) {
  const target = event.target as HTMLElement | null
  if (!target?.closest('.dropdown')) {
    openDropdown.value = null
  }
}

function handleKeydown(event: KeyboardEvent) {
  if (event.key === 'Escape') {
    mobileMenuOpen.value = false
    openDropdown.value = null
  }
}

function handleScroll() {
  isScrolled.value = window.scrollY > 24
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
    categories.value = await getProductCategories<ProductCategory[]>(controller.signal)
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
  document.addEventListener('keydown', handleKeydown)
  window.addEventListener('scroll', handleScroll, { passive: true })
  handleScroll()
})

onUnmounted(() => {
  categoryController?.abort()
  document.removeEventListener('click', handleOutsideClick)
  document.removeEventListener('keydown', handleKeydown)
  window.removeEventListener('scroll', handleScroll)
  document.body.classList.remove('cg-mobile-menu-open')
})
</script>

<template>
  <nav class="navbar navbar-expand-lg py-3 custom-navbar" :class="{ 'is-scrolled': isScrolled }">
    <div class="container cg-header-inner position-relative">
      <router-link class="navbar-brand d-lg-block d-none m-0 p-0 cg-logo-desktop" to="/">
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
              <div class="cg-search-bar">
                <input v-model="searchFilters.keyword" type="search" class="cg-filter-control cg-search-input"
                  :placeholder="t('search.placeholder')" :aria-label="t('search.label')">
                <button type="submit" class="cg-search-submit" :aria-label="t('search.submit')">
                  <i class="bi bi-search"></i>
                </button>
              </div>
            </form>
          </div>
        </div>
      </div>

      <button class="navbar-toggler" type="button" aria-controls="navbarSupportedContent"
        :aria-expanded="mobileMenuOpen" aria-label="Toggle navigation" @click="mobileMenuOpen = !mobileMenuOpen">
        <span class="navbar-toggler-icon"></span>
      </button>

      <div id="navbarSupportedContent" class="navbar-collapse d-lg-flex align-items-lg-center"
        :class="{ 'mobile-menu-open': mobileMenuOpen }">
        <div class="cg-mobile-menu-header d-lg-none">
          <span>Menu</span>
          <button type="button" class="cg-mobile-close" aria-label="Close navigation" @click="mobileMenuOpen = false">
            <i class="bi bi-x-lg" aria-hidden="true"></i>
          </button>
        </div>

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
                :aria-expanded="openDropdown === 'about'" :aria-label="t('nav.about')"
                @click.stop="toggleDropdown('about')"></button>
            </div>

            <div class="dropdown-menu cg-fit-dropdown" :class="{ show: openDropdown === 'about' }">
              <ul class="cg-fit-grid cg-cols-1">
                <li>
                  <router-link class="cg-fit-link" to="/about">
                    {{ t('breadcrumb.aboutus') }}
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/who-we-are">
                    {{ t('breadcrumb.who') }}
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/company-profile">
                    {{ t('breadcrumb.profile') }}
                  </router-link>
                </li>
                  <!-- <li>
                    <router-link class="cg-fit-link" to="/catalog">
                      {{ t('nav.catalog') }}
                    </router-link>
                  </li> -->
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
                :aria-expanded="openDropdown === 'products'" :aria-label="t('products.categories')"
                @click.stop="toggleDropdown('products')"></button>
            </div>

            <div class="dropdown-menu cg-fit-dropdown cg-products-panel" :class="{ show: openDropdown === 'products' }">
              <ul v-if="categories.length" class="cg-fit-grid cg-cols-3">
                <li v-for="category in categories" :key="category.id">
                  <router-link class="cg-fit-link" :to="productCategoryRoute(category)">
                    {{ localizedCategoryName(category) }}
                  </router-link>
                </li>
              </ul>
              <p v-else-if="categoryError" class="cg-category-error mb-0" role="status">
                {{ categoryError }}
              </p>
              <p v-else class="mb-0 text-muted small text-nowrap">
                {{ t('products.noCategories') }}
              </p>
            </div>
          </li>

          <!-- Dropdown Services -->
          <!-- <li class="nav-item dropdown cg-nav-dropdown">
            <div class="d-flex align-items-center">
              <router-link class="nav-link text-nowrap py-2"
                :class="{ active: route.path.startsWith('/services') || route.path.startsWith('/service/') }"
                to="/service/beverage-products-development">
                {{ t('nav.services') }}
              </router-link>
              <button type="button" class="nav-link dropdown-toggle dropdown-toggle-split py-2 px-1 cg-dropdown-arrow"
                :aria-expanded="openDropdown === 'services'" :aria-label="t('nav.services')"
                @click.stop="toggleDropdown('services')"></button>
            </div>

            <div class="dropdown-menu cg-fit-dropdown" :class="{ show: openDropdown === 'services' }">
              <ul class="cg-fit-grid cg-cols-1">
                <li>
                  <router-link class="cg-fit-link" to="/service/beverage-products-development">
                    {{ t('breadcrumb.development') }}
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/service/beverage-packaging-design">
                    {{ t('breadcrumb.packaging') }}
                  </router-link>
                </li>
                <li>
                  <router-link class="cg-fit-link" to="/service/beverage-private-label">
                    {{ t('breadcrumb.privateLabel') }}
                  </router-link>
                </li>
              </ul>
            </div>
          </li> -->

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

          <!-- <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/contact">
              {{ t('nav.contact') }}
            </router-link>
          </li> -->

          <li class="nav-item">
            <router-link class="nav-link text-nowrap py-2" active-class="active" to="/recruitment">
              {{ t('nav.recruitment') }}
            </router-link>
          </li>
        </ul>

        <!-- Desktop actions tách hẳn sang bên phải -->
        <div class="cg-desktop-actions d-none d-lg-flex align-items-center ms-lg-auto">
          <div class="cg-header-actions">
            <div class="cg-search-wrapper">
              <button type="button" class="cg-search-button" aria-label="Search">
                <i class="bi bi-search"></i>
              </button>

              <div class="cg-search-popover">
                <form @submit.prevent="submitSearch">
                  <div class="cg-search-bar">
                    <input v-model="searchFilters.keyword" type="search" class="cg-filter-control cg-search-input"
                      :placeholder="t('search.placeholder')" :aria-label="t('search.label')">
                    <button type="submit" class="cg-search-submit" :aria-label="t('search.submit')">
                      <i class="bi bi-search"></i>
                    </button>
                  </div>
                </form>
              </div>
            </div>

            <language-dropdown />
          </div>
        </div>
      </div>
    </div>
    <button v-if="mobileMenuOpen" type="button" class="cg-mobile-backdrop d-lg-none" aria-label="Close navigation"
      @click="mobileMenuOpen = false"></button>
  </nav>
</template>

<style scoped>
.custom-navbar {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  z-index: 1030;
  min-height: 96px;
  background: #ffffff;
  box-shadow: 0 5px 20px rgba(21, 67, 38, 0.06);
  transition:
    min-height 0.25s ease,
    box-shadow 0.25s ease;
}

/* Thu nhỏ thanh navbar và padding dọc khi scroll */
.custom-navbar.py-3.is-scrolled {
  padding-top: 0.35rem !important;
  padding-bottom: 0.35rem !important;
  min-height: 68px;
  box-shadow: 0 8px 26px rgba(21, 67, 38, 0.12);
}

.custom-navbar.is-scrolled .cg-header-inner {
  min-height: 68px;
}

.custom-navbar.is-scrolled .cg-brand-logo {
  height: 54px;
}

.custom-navbar.is-scrolled .cg-search-button {
  width: 34px;
  height: 34px;
  font-size: 1.05rem;
}

:global(#app > .custom-navbar) {
  width: 100%;
}

.cg-mobile-menu-header,
.cg-mobile-backdrop {
  display: none;
}

.cg-header-inner {
  width: min(1920px, 100%);
  min-height: 96px;
  margin: 0 auto;
  display: flex;
  align-items: center;
  gap: 1.25rem;
  transition: min-height 0.25s ease;
}

.custom-navbar.is-scrolled .cg-header-inner {
  min-height: 78px;
}

.navbar-collapse {
  flex: 1 1 auto;
  min-width: 0;
}

.cg-brand-logo {
  height: 82px;
  width: auto;
  object-fit: contain;
  transition: height 0.25s ease;
}

.custom-navbar.is-scrolled .cg-brand-logo {
  height: 64px;
}

.cg-menu {
  display: flex;
  align-items: center;
  justify-content: center;
  flex: 1;
  gap: clamp(0.25rem, 0.9vw, 1rem);
}

.custom-navbar .nav-link {
  position: relative;
  padding: 0.75rem 0.45rem !important;
  color: #405149;
  font-size: 0.96rem;
  font-weight: 600;
  letter-spacing: 0.04em;
  transition:
    color 0.2s ease,
    font-size 0.22s ease,
    padding 0.22s ease;
}

.custom-navbar.is-scrolled .nav-link {
  padding: 0.6rem 0.42rem !important;
  font-size: 0.86rem;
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
  font-size: 0.88rem;
  font-weight: 500;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  text-decoration: none;
  white-space: nowrap;
  transition: color 0.18s ease, transform 0.18s ease;
}

.custom-navbar.is-scrolled .cg-fit-link {
  font-size: 0.82rem;
}

.cg-fit-link:hover,
.cg-fit-link:focus,
.cg-fit-link.router-link-exact-active {
  color: #05733b;
  transform: translateX(4px);
}

@media (min-width: 992px) {
  /* Logo lấy đúng chiều rộng của nó; menu + nút chiếm phần còn lại.
     (Trước đây logo bị ép vào 2/12 cột nên tràn đè lên chữ HOME ở màn hình 992–1199px.) */
  .cg-header-inner {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    align-items: center;
    gap: 1rem;
    padding: 0 1.25rem;
  }

  /* Bên trái: Logo */
  .cg-logo-desktop {
    justify-self: start;
    display: flex !important;
    align-items: center;
  }

  /* Bên phải: Menu (co giãn) + Tìm kiếm/Ngôn ngữ (vừa nội dung) */
  .navbar-collapse {
    display: grid !important;
    grid-template-columns: minmax(0, 1fr) auto;
    align-items: center;
    width: 100%;
  }

  /* Ở giữa: Danh sách menu */
  .cg-menu {
    justify-content: center;
    margin: 0;
  }

  /* Bên phải: Tìm kiếm + Chuyển ngôn ngữ */
  .cg-desktop-actions {
    justify-self: end;
    display: flex !important;
    align-items: center;
    justify-content: flex-end;
    padding-left: 1rem;
    margin-left: 0 !important;
    border-left: 1px solid #e4ebe3;
  }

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

@media (min-width: 992px) and (max-width: 1199.98px) {
  .cg-brand-logo {
    height: 64px;
  }

  .custom-navbar.is-scrolled .cg-brand-logo {
    height: 52px;
  }

  .custom-navbar .nav-link {
    padding-inline: 0.3rem !important;
    font-size: 0.84rem;
    letter-spacing: 0.02em;
  }

  .custom-navbar.is-scrolled .nav-link {
    font-size: 0.8rem;
  }

  .cg-desktop-actions {
    padding-left: 0.6rem;
  }
}

@media (min-width: 1400px) {
  .custom-navbar .nav-link {
    font-size: 1.2rem;
  }

  .custom-navbar.is-scrolled .nav-link {
    font-size: 1rem;
  }
}

@media (max-width: 991.98px) {
  .custom-navbar {
    min-height: 78px;
  }

  .cg-header-inner {
    min-height: 78px;
    flex-wrap: nowrap;
    gap: 0.5rem;
  }

  .cg-header-inner > .navbar-brand {
    flex: 0 1 auto;
    min-width: 0;
  }

  .custom-navbar.is-scrolled,
  .custom-navbar.is-scrolled .cg-header-inner {
    min-height: 68px;
  }

  .navbar-collapse {
    position: fixed;
    inset: 0 0 0 auto;
    z-index: 1060;
    width: min(86vw, 380px);
    min-height: 100dvh;
    padding: 0 20px 24px;
    overflow-y: auto;
    background: #ffffff;
    box-shadow: -12px 0 32px rgba(20, 55, 34, 0.16);
    transform: translateX(100%);
    visibility: hidden;
    transition: transform 0.28s ease, visibility 0.28s ease;
  }

  .navbar-collapse.mobile-menu-open {
    transform: translateX(0);
    visibility: visible;
  }

  .cg-mobile-menu-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: 78px;
    border-bottom: 1px solid #e4ebe3;
    color: #05733b;
    font-size: 1.1rem;
    font-weight: 700;
  }

  .cg-mobile-close {
    width: 42px;
    height: 42px;
    border: 0;
    border-radius: 50%;
    background: #f2f7ef;
    color: #05733b;
    font-size: 1.1rem;
  }

  .cg-mobile-backdrop {
    position: fixed;
    inset: 0;
    z-index: 1055;
    display: block;
    width: 100%;
    height: 100%;
    border: 0;
    background: rgba(10, 31, 19, 0.42);
    backdrop-filter: blur(2px);
  }

  .cg-brand-mobile {
    display: block;
    height: 64px;
    max-width: 100%;
    object-fit: contain;
    transition: height 0.25s ease;
  }

  .custom-navbar.is-scrolled .cg-brand-mobile {
    height: 54px;
  }

  .cg-header-actions {
    margin-left: auto;
  }

  .navbar-toggler {
    flex: 0 0 auto;
  }
}

/* Điện thoại: logo nhỏ lại để logo, ngôn ngữ, tìm kiếm và nút menu nằm trên một hàng */
@media (max-width: 575.98px) {
  .cg-brand-mobile {
    height: 46px;
  }

  .custom-navbar.is-scrolled .cg-brand-mobile {
    height: 40px;
  }

  .cg-header-actions {
    gap: 0.25rem;
  }

  .navbar-toggler {
    padding: 0.3rem 0.45rem;
  }

  .cg-menu {
    display: block;
    padding: 0.75rem 0 1rem;
  }

  .custom-navbar .nav-link {
    padding: 0.75rem 1rem !important;
    font-size: 0.98rem;
  }

  .custom-navbar.is-scrolled .nav-link {
    font-size: 0.92rem;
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

:global(body.cg-mobile-menu-open) {
  overflow: hidden;
}
</style>