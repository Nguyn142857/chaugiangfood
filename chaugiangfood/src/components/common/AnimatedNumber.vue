<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'

const props = withDefaults(defineProps<{
  value: number
  suffix?: string
  duration?: number
  padStart?: number
}>(), {
  suffix: '',
  duration: 1600,
  padStart: 0
})

const elementRef = ref<HTMLElement | null>(null)
const displayedValue = ref(0)
let observer: IntersectionObserver | null = null
let animationFrame = 0
let hasAnimated = false

const formattedValue = computed(() =>
  `${String(Math.round(displayedValue.value)).padStart(props.padStart, '0')}${props.suffix}`
)

function runAnimation() {
  if (hasAnimated) return
  hasAnimated = true

  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    displayedValue.value = props.value
    return
  }

  const startTime = performance.now()
  const targetValue = props.value

  function update(now: number) {
    const progress = Math.min((now - startTime) / props.duration, 1)
    const easedProgress = 1 - Math.pow(1 - progress, 3)
    displayedValue.value = targetValue * easedProgress

    if (progress < 1) {
      animationFrame = requestAnimationFrame(update)
    } else {
      displayedValue.value = targetValue
    }
  }

  animationFrame = requestAnimationFrame(update)
}

watch(() => props.value, () => {
  if (hasAnimated) displayedValue.value = props.value
})

onMounted(() => {
  if (!elementRef.value) return

  observer = new IntersectionObserver(
    (entries) => {
      if (entries.some((entry) => entry.isIntersecting)) {
        runAnimation()
        observer?.disconnect()
      }
    },
    { threshold: 0.35 }
  )
  observer.observe(elementRef.value)
})

onBeforeUnmount(() => {
  observer?.disconnect()
  if (animationFrame) cancelAnimationFrame(animationFrame)
})
</script>

<template>
  <span ref="elementRef" class="animated-number">{{ formattedValue }}</span>
</template>
