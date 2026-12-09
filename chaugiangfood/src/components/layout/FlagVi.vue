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
    class="cg-flag-vi"
  >
    <g clip-path="url(#clip0_503_2795)">
      <rect width="28" height="20" rx="2" fill="white" />
      <mask
        id="mask0_503_2795"
        style="mask-type: alpha"
        maskUnits="userSpaceOnUse"
        x="0"
        y="0"
        width="28"
        height="20"
      >
        <rect width="28" height="20" rx="2" fill="white" />
      </mask>
      <g mask="url(#mask0_503_2795)">
        <rect width="28" height="20" fill="#EA403F" />
        <path
          fill-rule="evenodd"
          clip-rule="evenodd"
          d="M14 12.34L10.4733 14.8541L11.7745 10.7231L8.29366 8.1459L12.6246 8.1069L14 4L15.3754 8.1069L19.7063 8.1459L16.2255 10.7231L17.5267 14.8541L14 12.34Z"
          fill="#FFFE4E"
        />
      </g>
    </g>
    <defs>
      <clipPath id="clip0_503_2795">
        <rect width="28" height="20" rx="2" fill="white" />
      </clipPath>
    </defs>
  </svg>
</template>

<style scoped>
.cg-flag-vi {
  display: inline-block;
  border-radius: 2px;
  flex-shrink: 0;
  vertical-align: middle;
}
</style>