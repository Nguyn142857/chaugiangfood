<script setup lang="ts">
import { ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'

const props = withDefaults(defineProps<{
  placeholder?: string
  buttonLabel?: string
  navigateToProducts?: boolean
}>(), {
  placeholder: 'Interested in Chau Giang Beverage? Type me 👀',
  buttonLabel: 'Tìm kiếm',
  navigateToProducts: false
})

const emit = defineEmits<{
  search: [keyword: string]
}>()

const route = useRoute()
const router = useRouter()
const keyword = ref('')

watch(
  () => route.query.search,
  (value) => {
    keyword.value = typeof value === 'string' ? value : ''
  },
  { immediate: true }
)

function submitSearch() {
  const searchTerm = keyword.value.trim()
  emit('search', searchTerm)

  if (props.navigateToProducts) {
    void router.push({
      name: 'products2',
      query: searchTerm ? { search: searchTerm } : {}
    })
  }
}

function clearSearch() {
  keyword.value = ''
  emit('search', '')
}
</script>

<template>
  <form class="search-product" role="search" @submit.prevent="submitSearch">
    <label class="sr-only" for="product-search">
      Interested in Chau Giang Beverage? Type me 👀
    </label>

    <div class="search-pill">
      <input
        id="product-search"
        v-model="keyword"
        type="search"
        :placeholder="placeholder"
      >

      <button
        v-if="keyword"
        type="button"
        class="clear-btn"
        aria-label="Xóa từ khóa"
        @click="clearSearch"
      >
        ×
      </button>

      <!-- <button type="submit" class="search-btn" :aria-label="buttonLabel">
        <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <circle cx="11" cy="11" r="7.5" />
          <line x1="20.5" y1="20.5" x2="16.35" y2="16.35" />
        </svg>
      </button> -->
    </div>
  </form>
</template>

<style scoped>
.search-product {
  display: flex;
  justify-content: center;
  width: 100%;
}

.search-pill {
  display: flex;
  align-items: center;
  width: 100%;
  height: 100px;
  padding: 4px 6px 4px 20px;
  border: 2px solid #8cc540;
  border-radius: 9999px;
  background: #ffffff;
  box-shadow: 0 4px 14px rgba(140, 197, 64, 0.14);
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
}

.search-pill:focus-within {
  border-color: #08733c;
  box-shadow: 0 0 0 4px rgba(140, 197, 64, 0.24);
}

.search-pill input {
  min-width: 0;
  flex: 1;
  height: 100%;
  border: 0;
  background: transparent;
  color: #1e3928;
  font: inherit;
  font-size: 0.96rem;
  outline: none;
}

.search-pill input::placeholder {
  color: #7c8b82;
}

/* Ẩn nút x mặc định của trình duyệt trên input[type="search"] */
.search-pill input::-webkit-search-cancel-button {
  -webkit-appearance: none;
  appearance: none;
}

.clear-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 28px;
  height: 28px;
  margin-right: 4px;
  border: 0;
  border-radius: 50%;
  background: transparent;
  color: #7c8b82;
  font-size: 1.2rem;
  line-height: 1;
  cursor: pointer;
  transition: background-color 0.18s ease, color 0.18s ease;
}

.clear-btn:hover {
  background: #f0f5ee;
  color: #1e3928;
}

.search-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 38px;
  height: 38px;
  flex-shrink: 0;
  border: 0;
  border-radius: 50%;
  background: linear-gradient(135deg, #8cc540 0%, #08733c 100%);
  color: #ffffff;
  cursor: pointer;
  transition: transform 0.18s ease, filter 0.18s ease;
}

.search-btn:hover {
  filter: brightness(1.06);
  transform: scale(1.04);
}

.search-btn:active {
  transform: scale(0.97);
}

.sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border: 0;
}

@media (max-width: 480px) {
  .search-pill {
    height: 46px;
    padding-left: 16px;
  }

  .search-btn {
    width: 34px;
    height: 34px;
  }
}
</style>