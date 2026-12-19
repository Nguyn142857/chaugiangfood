<script setup lang="ts">
import { ref } from 'vue'
import Costco from '../../../assets/social image - square/costco.png'
import Walmart from '../../../assets/social image - square/walmart.png'

const speed = ref(82)

// Mỗi block gồm 1 chữ "Approved by" đi kèm các logo bên cạnh
const blocks = [
  {
    label: 'Approved by',
    items: [
      { name: 'Costco', src: Costco },
      { name: 'Walmart', src: Walmart }
    ]
  },
  {
    label: 'Approved by',
    items: [
      { name: 'Costco', src: Costco },
      { name: 'Walmart', src: Walmart }
    ]
  },
  {
    label: 'Approved by',
    items: [
      { name: 'Costco', src: Costco },
      { name: 'Walmart', src: Walmart }
    ]
  }
]
</script>

<template>
  <section class="approved-marquee-section py-4">
    <div class="container">
      <div class="marquee-viewport">
        <div
          class="marquee-track"
          :style="{ '--marquee-duration': `${speed}s` }"
        >
          <!-- Cụm 1 -->
          <div class="marquee-group">
            <template v-for="(block, bIdx) in blocks" :key="`g1-b-${bIdx}`">
              <span class="approved-label">{{ block.label }}</span>
              <div
                v-for="(logo, lIdx) in block.items"
                :key="`g1-${bIdx}-${lIdx}`"
                class="logo-item"
              >
                <img loading="lazy" decoding="async" :src="logo.src" :alt="logo.name" />
              </div>
            </template>
          </div>

          <!-- Cụm 2 (Nhân bản y hệt cụm 1 để nối đuôi mượt mà) -->
          <div class="marquee-group" aria-hidden="true">
            <template v-for="(block, bIdx) in blocks" :key="`g2-b-${bIdx}`">
              <span class="approved-label">{{ block.label }}</span>
              <div
                v-for="(logo, lIdx) in block.items"
                :key="`g2-${bIdx}-${lIdx}`"
                class="logo-item"
              >
                <img loading="lazy" decoding="async" :src="logo.src" :alt="logo.name" />
              </div>
            </template>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.approved-marquee-section {
  background: #ffffff;
  overflow: hidden;
}

.marquee-viewport {
  position: relative;
  width: 100%;
  overflow: hidden;
  mask-image: linear-gradient(
    to right,
    transparent 0%,
    #000 5%,
    #000 95%,
    transparent 100%
  );
  -webkit-mask-image: linear-gradient(
    to right,
    transparent 0%,
    #000 5%,
    #000 95%,
    transparent 100%
  );
}

.marquee-track {
  display: flex;
  width: max-content;
  animation: scroll-left var(--marquee-duration, 18s) linear infinite;
}

.marquee-viewport:hover .marquee-track {
  animation-play-state: paused;
}

.marquee-group {
  display: flex;
  align-items: center;
  gap: 4.5rem;
  padding-right: 4.5rem;
}

.approved-label {
  flex-shrink: 0;
  color: #444444;
  font-size: 3.5rem;
  font-weight: 900;
  line-height: 1;
  text-transform: uppercase;
  letter-spacing: 0.04em;
  white-space: nowrap;
}

.logo-item {
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.logo-item img {
  height: 150px;
  width: auto;
  object-fit: contain;
  transition: transform 0.2s ease;
}

.logo-item img:hover {
  transform: scale(1.06);
}

@keyframes scroll-left {
  0% {
    transform: translateX(0);
  }
  100% {
    transform: translateX(-50%);
  }
}

@media (max-width: 767.98px) {
  .marquee-group {
    gap: 2.5rem;
    padding-right: 2.5rem;
  }

  .approved-label {
    font-size: 1.65rem;
  }

  .logo-item img {
    height: 80px;
  }
}
</style>