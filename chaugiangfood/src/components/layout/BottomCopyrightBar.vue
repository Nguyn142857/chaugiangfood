<template>
  <div
    class="cg-footer-bottom mt-5 px-4 py-3 d-flex flex-column flex-md-row justify-content-between align-items-center gap-2">
    <p class="mb-0 small cg-bottom-text">
      © {{ new Date().getFullYear() }} <strong>Chau Giang Food Processing Trade Co., Ltd.</strong> All rights reserved.
    </p>
    <!-- <p class="mb-0 small cg-bottom-text">
      Designed by <strong>Nguyen142857</strong>
    </p> -->
    <p class="mb-0 small cg-bottom-badge">
      OEM / ODM Beverage Manufacturer in Vietnam
    </p>
  </div>
</template>

<style scoped>
.cg-footer-bottom {
  background: rgba(14, 18, 16, 0.94);
  backdrop-filter: blur(8px);
  border: 1px solid rgba(140, 197, 64, 0.25);
  border-radius: 12px;
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.28);
}

.cg-bottom-text {
  color: #cbd5cf;
}

.cg-bottom-text strong {
  color: #a7cf52;
}

.cg-bottom-badge {
  color: #b7e263;
  font-weight: 600;
  background: rgba(140, 197, 64, 0.14);
  border: 1px solid rgba(140, 197, 64, 0.35);
  padding: 4px 12px;
  border-radius: 999px;
}
</style>