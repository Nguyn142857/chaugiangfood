<script setup lang="ts">
/**
 * Thanh danh mục trượt ngang dạng viên thuốc: các tab rộng theo nội dung,
 * nút ‹ › trượt từng tab, tab đang chọn đổi nền gradient #8CC540 -> #05733B,
 * kéo/vuốt được bằng chuột và cảm ứng.
 */
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'

export interface SliderItem {
  key: string
  label: string
  count?: number
}

const props = defineProps<{
  items: SliderItem[]
  activeKey: string
  navLabel: string
  prevLabel: string
  nextLabel: string
}>()

const emit = defineEmits<{ select: [key: string] }>()

const viewportRef = ref<HTMLElement | null>(null)
const trackRef = ref<HTMLElement | null>(null)
const offset = ref(0)
const maxOffset = ref(0)
const dragging = ref(false)

const canPrev = computed(() => offset.value > 1)
const canNext = computed(() => offset.value < maxOffset.value - 1)
const overflowing = computed(() => maxOffset.value > 1)

function tabs(): HTMLElement[] {
  return trackRef.value ? [...trackRef.value.querySelectorAll<HTMLElement>('[data-slider-tab]')] : []
}

function clamp(value: number) {
  return Math.min(Math.max(value, 0), maxOffset.value)
}

function activeTab() {
  return tabs().find((tab) => tab.dataset.key === props.activeKey)
}

function measure() {
  const viewport = viewportRef.value
  const track = trackRef.value
  if (!viewport || !track) return
  maxOffset.value = Math.max(0, track.scrollWidth - viewport.clientWidth)
  offset.value = clamp(offset.value)
  if (!dragging.value) reveal(activeTab())
}

/** Trượt sang tab kế tiếp/trước đó (giống Swiper: mỗi lần một tab). */
function slide(direction: 1 | -1) {
  const lefts = tabs().map((tab) => tab.offsetLeft)
  const target = direction === 1
    ? lefts.find((left) => left > offset.value + 16)
    : [...lefts].reverse().find((left) => left < offset.value - 16)
  offset.value = clamp(target ?? (direction === 1 ? maxOffset.value : 0))
}

/** Đưa tab vào vùng nhìn thấy (khi chọn bằng bàn phím hoặc đổi route). */
function reveal(tab: HTMLElement | undefined) {
  const viewport = viewportRef.value
  if (!tab || !viewport) return
  const gutter = 8
  if (tab.offsetLeft - gutter < offset.value) {
    offset.value = clamp(tab.offsetLeft - gutter)
  } else if (tab.offsetLeft + tab.offsetWidth + gutter > offset.value + viewport.clientWidth) {
    offset.value = clamp(tab.offsetLeft + tab.offsetWidth + gutter - viewport.clientWidth)
  }
}

// ---- Kéo / vuốt ----
let startX = 0
let startOffset = 0
let pointerId: number | null = null
let suppressClick = false

function onPointerDown(event: PointerEvent) {
  if (!overflowing.value || event.button !== 0) return
  pointerId = event.pointerId
  startX = event.clientX
  startOffset = offset.value
  suppressClick = false
}

function onPointerMove(event: PointerEvent) {
  if (pointerId !== event.pointerId) return
  const delta = event.clientX - startX
  if (!dragging.value && Math.abs(delta) < 6) return
  if (!dragging.value) {
    dragging.value = true
    try {
      viewportRef.value?.setPointerCapture(event.pointerId)
    } catch {
      // Con trỏ đã nhả trước khi kịp bắt: vẫn kéo bình thường
    }
  }
  offset.value = clamp(startOffset - delta)
}

function onPointerUp(event: PointerEvent) {
  if (pointerId !== event.pointerId) return
  if (dragging.value) suppressClick = true
  dragging.value = false
  pointerId = null
}

/** Sau khi kéo, không coi lần thả chuột là cú bấm chọn tab. */
function onClickCapture(event: MouseEvent) {
  if (suppressClick) {
    event.preventDefault()
    event.stopPropagation()
    suppressClick = false
  }
}

function select(item: SliderItem, event: MouseEvent) {
  reveal(event.currentTarget as HTMLElement)
  emit('select', item.key)
}

let resizeObserver: ResizeObserver | null = null

onMounted(() => {
  resizeObserver = new ResizeObserver(() => measure())
  if (viewportRef.value) resizeObserver.observe(viewportRef.value)
  if (trackRef.value) resizeObserver.observe(trackRef.value)
  measure()
  void document.fonts?.ready.then(() => measure())
})

onBeforeUnmount(() => resizeObserver?.disconnect())

watch(() => props.items, async () => {
  await nextTick()
  measure()
}, { deep: true })

watch(() => props.activeKey, async () => {
  await nextTick()
  reveal(activeTab())
})
</script>

<template>
  <div class="cat-slider" :class="{ 'is-overflowing': overflowing }" dir="ltr">
    <button v-show="overflowing" type="button" class="cat-slider-arrow is-prev" :disabled="!canPrev"
      :aria-label="prevLabel" @click="slide(-1)">
      <i class="bi bi-chevron-left" aria-hidden="true"></i>
    </button>

    <div ref="viewportRef" class="cat-slider-viewport" :class="{ 'is-dragging': dragging }"
      @pointerdown="onPointerDown" @pointermove="onPointerMove" @pointerup="onPointerUp"
      @pointercancel="onPointerUp" @click.capture="onClickCapture">
      <div ref="trackRef" class="cat-slider-track" role="tablist" :aria-label="navLabel"
        :style="{ transform: `translate3d(${-offset}px, 0, 0)` }">
        <button v-for="item in items" :key="item.key" type="button" role="tab" class="cat-slider-tab"
          :class="{ 'is-active': item.key === activeKey }" :aria-selected="item.key === activeKey"
          :data-key="item.key" data-slider-tab @click="select(item, $event)"
          @focus="reveal($event.currentTarget as HTMLElement)">
          <span class="cat-slider-label">{{ item.label }}</span>
          <span v-if="item.count !== undefined" class="cat-slider-count">{{ item.count }}</span>
        </button>
      </div>
    </div>

    <button v-show="overflowing" type="button" class="cat-slider-arrow is-next" :disabled="!canNext"
      :aria-label="nextLabel" @click="slide(1)">
      <i class="bi bi-chevron-right" aria-hidden="true"></i>
    </button>
  </div>
</template>

<style scoped>
.cat-slider {
  --slider-green: #05733b;
  --slider-lime: #8cc540;
  --slider-gradient: linear-gradient(135deg, #8cc540 0%, #05733b 100%);
  --slider-ink: #5b6e63;
  --slider-ease: cubic-bezier(0.22, 0.8, 0.2, 1);
  position: relative;
  display: flex;
  align-items: center;
  gap: 0.6rem;
  min-width: 0;
}

.cat-slider-viewport {
  position: relative;
  flex: 1 1 auto;
  min-width: 0;
  overflow: hidden;
  padding: 4px 0;
  touch-action: pan-y;
  cursor: default;
}

.cat-slider.is-overflowing .cat-slider-viewport {
  cursor: grab;
  mask-image: linear-gradient(90deg, transparent 0, #000 18px, #000 calc(100% - 18px), transparent 100%);
}

.cat-slider-viewport.is-dragging {
  cursor: grabbing;
}

.cat-slider-track {
  position: relative;
  display: flex;
  align-items: center;
  gap: 0.55rem;
  width: max-content;
  transition: transform 0.9s var(--slider-ease);
  will-change: transform;
}

.cat-slider-viewport.is-dragging .cat-slider-track {
  transition: none;
}

.cat-slider-tab {
  display: inline-flex;
  align-items: center;
  gap: 0.45rem;
  flex: 0 0 auto;
  padding: 0.58rem 1.15rem;
  border: 1px solid #d5e5d2;
  border-radius: 999px;
  background: #f5f9f2;
  color: var(--slider-ink);
  font: inherit;
  font-size: 0.96rem;
  font-weight: 600;
  white-space: nowrap;
  cursor: pointer;
  user-select: none;
  transition:
    background 0.35s ease,
    border-color 0.35s ease,
    color 0.35s ease,
    box-shadow 0.35s ease,
    transform 0.25s ease;
}

.cat-slider-tab:hover:not(.is-active) {
  border-color: var(--slider-lime);
  background: #eaf5e2;
  color: var(--slider-green);
}

.cat-slider-tab.is-active {
  border-color: transparent;
  background: var(--slider-gradient);
  color: #fff;
  box-shadow: 0 8px 20px rgba(5, 115, 59, 0.22);
}

.cat-slider-tab:active {
  transform: scale(0.97);
}

.cat-slider-tab:focus-visible {
  outline: 2px solid var(--slider-lime);
  outline-offset: 2px;
}

.cat-slider-count {
  min-width: 1.45rem;
  padding: 0.08rem 0.45rem;
  border-radius: 999px;
  background: #e3efe0;
  color: var(--slider-ink);
  font-size: 0.75rem;
  font-weight: 700;
  line-height: 1.35;
  text-align: center;
  transition: background-color 0.35s ease, color 0.35s ease;
}

.cat-slider-tab.is-active .cat-slider-count {
  background: rgba(255, 255, 255, 0.24);
  color: #fff;
}

.cat-slider-arrow {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex: 0 0 auto;
  width: 40px;
  height: 40px;
  border: 0;
  border-radius: 999px;
  background: var(--slider-gradient);
  color: #fff;
  font-size: 1rem;
  cursor: pointer;
  box-shadow: 0 6px 16px rgba(5, 115, 59, 0.22);
  transition: opacity 0.25s ease, transform 0.25s ease;
}

.cat-slider-arrow:hover:not(:disabled) {
  transform: scale(1.06);
}

.cat-slider-arrow:disabled {
  opacity: 0.35;
  cursor: default;
  box-shadow: none;
}

.cat-slider-arrow:focus-visible {
  outline: 2px solid var(--slider-lime);
  outline-offset: 2px;
}

@media (max-width: 575.98px) {
  .cat-slider-arrow {
    width: 34px;
    height: 34px;
    font-size: 0.9rem;
  }

  .cat-slider-tab {
    padding: 0.5rem 0.9rem;
    font-size: 0.9rem;
  }
}

@media (prefers-reduced-motion: reduce) {
  .cat-slider-track,
  .cat-slider-tab,
  .cat-slider-count,
  .cat-slider-arrow {
    transition: none; 
  }
}
</style>