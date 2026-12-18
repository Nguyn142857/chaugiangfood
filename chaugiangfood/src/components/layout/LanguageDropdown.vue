<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import FlagVi from './FlagVi.vue'
import FlagEn from './FlagEn.vue'
import FlagCn from './FlagCn.vue'
import FlagAr from './FlagAr.vue'
import { htmlLang, type LanguageCode } from '../../i18n'

type LangCode = LanguageCode

interface LangItem {
  code: LangCode
  label: string
  short: string
}

const { locale } = useI18n()
const isOpen = ref(false)
const wrapperRef = ref<HTMLElement | null>(null)

const languages: LangItem[] = [
  { code: 'en', label: 'English', short: 'EN' },
  { code: 'vi', label: 'Tiếng Việt', short: 'VI' },
  { code: 'zh', label: '中文', short: 'ZH' },
  { code: 'ar', label: 'العربية', short: 'AR' }
]

const currentLang = computed<LangItem>(() => {
  return languages.find((item) => item.code === locale.value) || languages[0]
})

const selectLang = (code: LangCode) => {
  locale.value = code
  localStorage.setItem('lang', code)
  applyDocumentDirection(code)
  isOpen.value = false
}

function applyDocumentDirection(code: LangCode) {
  const isArabic = code === 'ar'
  document.documentElement.lang = htmlLang[code]
  document.documentElement.dir = isArabic ? 'rtl' : 'ltr'
}

watch(locale, (code) => {
  applyDocumentDirection(code as LangCode)
})

const handleClickOutside = (event: MouseEvent) => {
  if (wrapperRef.value && !wrapperRef.value.contains(event.target as Node)) {
    isOpen.value = false
  }
}

onMounted(() => {
  document.addEventListener('click', handleClickOutside)
  applyDocumentDirection(locale.value as LangCode)
})
onUnmounted(() => document.removeEventListener('click', handleClickOutside))
</script>

<template>
  <div class="cg-lang-wrapper position-relative" ref="wrapperRef">
    <!-- Nút bấm hiện cờ đang chọn trên thanh menu -->
    <button
      type="button"
      class="cg-lang-trigger d-flex align-items-center gap-2"
      @click="isOpen = !isOpen"
      :aria-expanded="isOpen"
    >
      <FlagVi v-if="currentLang.code === 'vi'" :width="24" :height="17" />
      <FlagEn v-else-if="currentLang.code === 'en'" :size="20" />
      <FlagCn v-else-if="currentLang.code === 'zh'" :size="20" />
      <FlagAr v-else :size="20" />

      <span class="cg-lang-code">{{ currentLang.short }}</span>
      <i class="bi bi-chevron-down cg-chevron" :class="{ 'is-open': isOpen }"></i>
    </button>

    <!-- Danh sách cờ xổ xuống -->
    <ul class="cg-lang-menu shadow-sm" :class="{ 'is-open': isOpen }">
      <li v-for="lang in languages" :key="lang.code" class="cg-lang-item">
        <button
          type="button"
          class="cg-lang-option d-flex align-items-center justify-content-between w-100"
          :class="{ 'is-active': locale === lang.code }"
          @click="selectLang(lang.code)"
        >
          <span class="d-flex align-items-center gap-2">
            <FlagVi v-if="lang.code === 'vi'" :width="24" :height="17" />
            <FlagEn v-else-if="lang.code === 'en'" :size="20" />
            <FlagCn v-else-if="lang.code === 'zh'" :size="20" />
            <FlagAr v-else :size="20" />
            <span>{{ lang.label }}</span>
          </span>
          <i v-if="locale === lang.code" class="bi bi-check2 text-success fw-bold"></i>
        </button>
      </li>
    </ul>
  </div>
</template>

<style lang="scss" scoped>
.cg-lang-trigger {
  background-color: #ffffff;
  border: 1px solid #d5e6cf;
  border-radius: 999px;
  padding: 5px 12px;
  color: #1e3928;
  font-size: 0.875rem;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.2s ease;

  &:hover {
    border-color: #8cc540;
    background-color: #f6faf4;
  }
}

.cg-lang-code {
  line-height: 1;
}

.cg-chevron {
  font-size: 0.75rem;
  transition: transform 0.2s ease;

  &.is-open {
    transform: rotate(180deg);
  }
}

.cg-lang-menu {
  display: none;
  position: absolute;
  top: calc(100% + 8px);
  right: 0;
  min-width: 155px;
  list-style: none;
  margin: 0;
  padding: 6px;
  background-color: #ffffff;
  border: 1px solid #dcead6;
  border-radius: 12px;
  z-index: 1050;

  &.is-open {
    display: block;
  }
}

.cg-lang-item {
  list-style: none;
}

.cg-lang-option {
  background: transparent;
  border: 0;
  border-radius: 8px;
  padding: 8px 10px;
  color: #23332a;
  font-size: 0.875rem;
  font-weight: 500;
  cursor: pointer;
  transition: background-color 0.15s ease, color 0.15s ease;

  &:hover {
    background-color: #f3f9ee;
    color: #05733b;
  }

  &.is-active {
    background-color: rgba(140, 197, 64, 0.18);
    color: #05733b;
    font-weight: 600;
  }
}
</style>