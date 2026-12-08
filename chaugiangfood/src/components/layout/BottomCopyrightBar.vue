<template>
  <div
    class="cg-footer-bottom mt-5 px-4 py-3 d-flex flex-column flex-sm-row justify-content-between align-items-center gap-2">
    <p class="mb-0 small cg-bottom-text">
      © {{ new Date().getFullYear() }} <strong>Chau Giang Food Processing Trade Co., Ltd.</strong> All rights reserved.
    </p>
    <p class="mb-0 small cg-bottom-badge">
      OEM / ODM Beverage Manufacturer in Vietnam
    </p>
  </div>
</template>

<style scoped>
.cg-footer-bottom {
  background: rgba(255, 255, 255, 0.88);
  backdrop-filter: blur(6px);
  border: 1px solid #cfe3c7;
  border-radius: 12px;
  box-shadow: 0 4px 14px rgba(5, 115, 59, 0.06);
}

.cg-bottom-text {
  color: #3f5247;
}

.cg-bottom-text strong {
  color: #05733B;
}

.cg-bottom-badge {
  color: #05733B;
  font-weight: 600;
  background: rgba(140, 197, 64, 0.16);
  border: 1px solid rgba(140, 197, 64, 0.45);
  padding: 4px 12px;
  border-radius: 999px;
}
</style>    