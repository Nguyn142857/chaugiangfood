<script setup lang="ts">
defineProps<{
  searchQuery: string
  refreshable?: boolean
}>()

const emit = defineEmits<{
  'update:searchQuery': [value: string]
  refresh: []
}>()

function updateSearch(event: Event) {
  emit('update:searchQuery', (event.target as HTMLInputElement).value)
}
</script>

<template>
  <div class="table-toolbar">
    <label class="search-box">
      <span aria-hidden="true">⌕</span>
      <input
        type="search"
        :value="searchQuery"
        placeholder="Tìm trong danh sách..."
        @input="updateSearch"
      >
    </label>
    <slot />
    <button v-if="refreshable" class="secondary-button" type="button" @click="$emit('refresh')">
      Làm mới
    </button>
  </div>
</template>
