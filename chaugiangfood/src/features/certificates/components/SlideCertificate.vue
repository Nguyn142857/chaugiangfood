<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import SlideCer1 from '../../../assets/social image - square/CERTIFICATES1.png'
import SlideCer2 from '../../../assets/social image - square/CERTIFICATES2.png'
import SlideCer3 from '../../../assets/social image - square/CERTIFICATES3.png'
import SlideCer4 from '../../../assets/social image - square/CERTIFICATES4.png'
import SlideCer5 from '../../../assets/social image - square/CERTIFICATES5.png'
import SlideCer6 from '../../../assets/social image - square/CERTIFICATES6.png'
import SlideCer7 from '../../../assets/social image - square/CERTIFICATES7.png'
import SlideCer8 from '../../../assets/social image - square/CERTIFICATES8.png'
import SlideCer9 from '../../../assets/social image - square/CERTIFICATES9.png'
import SlideCer10 from '../../../assets/social image - square/costco.png'
import SlideCer11 from '../../../assets/social image - square/walmart.png'
interface CertificateSlide {
  image: string
  alt: string
}

const slides: CertificateSlide[] = [
  { image: SlideCer1, alt: 'Certificate 1 - FDA' },
  { image: SlideCer2, alt: 'Certificate 2 - HALAL' },
  { image: SlideCer3, alt: 'Certificate 3 - BRC' },
  { image: SlideCer4, alt: 'Certificate 4 - BSCI' },
  { image: SlideCer5, alt: 'Certificate 5 - SMETA' },
  { image: SlideCer6, alt: 'Certificate 6 - FSSC 22000' },
  { image: SlideCer7, alt: 'Certificate 7 - HACCP' },
  { image: SlideCer8, alt: 'Certificate 8 - GMP' },
  { image: SlideCer9, alt: 'Certificate 9 - ISO' },
  { image: SlideCer10, alt: 'Certificate 10 - COSTCO' },
    { image: SlideCer11, alt: 'Certificate 11 - WALMART' }
]

const duplicatedSlides = computed   (() => [...slides, ...slides])

const viewportRef = ref<HTMLElement | null>(null)
const trackRef = ref<HTMLElement | null>(null)

const isDragging = ref(false)
const isHovered = ref(false)

let rafId: number | null = null
let lastTimestamp = 0
let offsetX = 0
let startX = 0
let dragStartOffset = 0
const autoSpeedPxPerSec = 62 

function normalizeOffset(halfWidth: number) {
  if (halfWidth <= 0) return
  if (offsetX <= -halfWidth) {
    offsetX += halfWidth
  } else if (offsetX > 0) {
    offsetX -= halfWidth
  }
}

function applyTransform() {
  if (trackRef.value) {
    trackRef.value.style.transform = `translate3d(${offsetX}px, 0, 0)`
  }
}

function step(timestamp: number) {
  if (!lastTimestamp) lastTimestamp = timestamp
  const deltaSec = (timestamp - lastTimestamp) / 1000
  lastTimestamp = timestamp

  const track = trackRef.value
  if (track && !isDragging.value && !isHovered.value) {
    const halfWidth = track.scrollWidth / 2
    if (halfWidth > 0) {
      offsetX -= autoSpeedPxPerSec * deltaSec
      normalizeOffset(halfWidth)
      applyTransform()
    }
  }

  rafId = requestAnimationFrame(step)
}

function handlePointerDown(e: PointerEvent) {
  if (!viewportRef.value) return
  isDragging.value = true
  startX = e.clientX
  dragStartOffset = offsetX
  viewportRef.value.setPointerCapture(e.pointerId)
}

function handlePointerMove(e: PointerEvent) {
  if (!isDragging.value || !trackRef.value) return
  const halfWidth = trackRef.value.scrollWidth / 2
  const deltaX = e.clientX - startX
  offsetX = dragStartOffset + deltaX
  normalizeOffset(halfWidth)
  applyTransform()
}

function handlePointerUp(e: PointerEvent) {
  if (!isDragging.value) return
  isDragging.value = false
  if (viewportRef.value?.hasPointerCapture(e.pointerId)) {
    viewportRef.value.releasePointerCapture(e.pointerId)
  }
  lastTimestamp = performance.now()
}

onMounted(() => {
  rafId = requestAnimationFrame(step)
})

onBeforeUnmount(() => {
  if (rafId !== null) {
    cancelAnimationFrame(rafId)
  }
})
</script>

<template>
  <section class="slide-certificates py-4" aria-label="Certificate Slides">
    <div class="container">
      <div
        ref="viewportRef"
        class="marquee-viewport"
        :class="{ 'is-dragging': isDragging }"
        @mouseenter="isHovered = true"
        @mouseleave="isHovered = false"
        @pointerdown="handlePointerDown"
        @pointermove="handlePointerMove"
        @pointerup="handlePointerUp"
        @pointercancel="handlePointerUp"
      >
        <div ref="trackRef" class="marquee-track">
          <div
            v-for="(slide, index) in duplicatedSlides"
            :key="index"
            class="slide-item"
          >
            <img
              :src="slide.image"
              :alt="slide.alt"
              class="slide-image"
              loading="lazy"
              draggable="false"
            />
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.slide-certificates {
  width: 100%;
  background-color: #ffffff;
}

.marquee-viewport {
  width: 100%;
  overflow: hidden;
  padding: 12px 0;
  cursor: grab;
  user-select: none;
  touch-action: pan-y;
}

.marquee-viewport.is-dragging {
  cursor: grabbing;
}

.marquee-track {
  display: flex;
  align-items: center;
  gap: 20px;
  width: max-content;
  will-change: transform;
}

.slide-item {
  flex: 0 0 auto;
  width: 220px;
  aspect-ratio: 1 / 1;
  border-radius: 12px;
  padding: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.slide-item:hover {
  transform: translateY(-4px);
}

.slide-image {
  width: 100%;
  height: 100%;
  object-fit: contain;
  pointer-events: none;
}

@media (max-width: 767.98px) {
  .slide-item {
    width: 165px;
  }
}
</style>