<script setup lang="ts">
defineProps<{
  currentPage: number
  totalPages: number
}>()

defineEmits<{
  change: [page: number]
}>()
</script>

<template>
  <div v-if="totalPages > 1" class="pagination">
    <span>Trang {{ currentPage + 1 }} / {{ totalPages }}</span>
    <div>
      <button
        type="button"
        class="secondary-button"
        :disabled="currentPage === 0"
        @click="$emit('change', currentPage - 1)"
      >
        Trước
      </button>
      <button
        type="button"
        class="secondary-button"
        :disabled="currentPage + 1 >= totalPages"
        @click="$emit('change', currentPage + 1)"
      >
        Tiếp
      </button>
    </div>
  </div>
</template>
