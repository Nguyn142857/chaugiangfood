<script setup lang="ts">
withDefaults(
  defineProps<{
    width?: number | string
    height?: number | string
  }>(),
  {
    width: 28,
    height: 20
  }
)
</script>

<template>
  <svg
    :width="width"
    :height="height"
    viewBox="0 -4 28 28"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
    aria-hidden="true"
    role="img"
    class="cg-flag-sa"
  >
    <g clip-path="url(#clip0_sa_flag)">
      <rect width="28" height="20" rx="2" fill="#006C35" />
      <!-- Thư pháp Shahada rút gọn cách điệu -->
      <path
        d="M6.2 7.2H9.6M7.9 5.6V8.6M11.4 5.4V8.4C11.4 8.9 11.8 9.2 12.4 9.2H15.2M16.8 5.6V8.8M18.8 6.4C18.8 5.9 19.3 5.6 19.9 5.6C20.5 5.6 21 5.9 21 6.4V8.8M22.2 5.4V8.8"
        stroke="#FFFFFF"
        stroke-width="1.05"
        stroke-linecap="round"
        stroke-linejoin="round"
      />
      <!-- Thanh kiếm -->
      <line
        x1="7.2"
        y1="12.8"
        x2="21.4"
        y2="12.8"
        stroke="#FFFFFF"
        stroke-width="1.35"
        stroke-linecap="round"
      />
      <!-- Chuôi kiếm bên trái -->
      <path
        d="M7.2 11.4V14.2M5.8 12.1V13.5"
        stroke="#FFFFFF"
        stroke-width="1.25"
        stroke-linecap="round"
      />
    </g>
    <defs>
      <clipPath id="clip0_sa_flag">
        <rect width="28" height="20" rx="2" fill="white" />
      </clipPath>
    </defs>
  </svg>
</template>

<style scoped>
.cg-flag-sa {
  display: inline-block;
  border-radius: 2px;
  flex-shrink: 0;
  vertical-align: middle;
}
</style>