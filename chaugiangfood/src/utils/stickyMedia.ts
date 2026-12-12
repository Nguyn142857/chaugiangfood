import { onMounted, onUnmounted, ref, type CSSProperties, type Ref } from 'vue'

export function useStickyMedia(
  columnRef: Ref<HTMLElement | null>,
  mediaRef: Ref<HTMLElement | null>
) {
  const mediaStyle = ref<CSSProperties>({})
  let animationFrame: number | null = null

  function updatePosition() {
    const column = columnRef.value
    const media = mediaRef.value

    if (!column || !media || window.innerWidth <= 820) {
      mediaStyle.value = {}
      return
    }

    const columnRect = column.getBoundingClientRect()
    const mediaRect = media.getBoundingClientRect()
    const headerHeight = document.querySelector<HTMLElement>('.custom-navbar')?.getBoundingClientRect().height || 128
    const topOffset = headerHeight + 24
    const columnTop = columnRect.top + window.scrollY
    const columnBottom = columnRect.bottom + window.scrollY
    const startScroll = columnTop - topOffset
    const endScroll = columnBottom - topOffset - mediaRect.height

    if (window.scrollY < startScroll) {
      mediaStyle.value = {}
      return
    }

    if (window.scrollY >= endScroll) {
      mediaStyle.value = {
        position: 'absolute',
        top: `${Math.max(0, columnRect.height - mediaRect.height)}px`,
        left: '0',
        width: `${columnRect.width}px`
      }
      return
    }

    mediaStyle.value = {
      position: 'fixed',
      top: `${topOffset}px`,
      left: `${columnRect.left}px`,
      width: `${columnRect.width}px`
    }
  }

  function scheduleUpdate() {
    if (animationFrame !== null) cancelAnimationFrame(animationFrame)
    animationFrame = requestAnimationFrame(updatePosition)
  }

  onMounted(() => {
    window.addEventListener('scroll', scheduleUpdate, { passive: true })
    window.addEventListener('resize', scheduleUpdate)
    updatePosition()
  })

  onUnmounted(() => {
    window.removeEventListener('scroll', scheduleUpdate)
    window.removeEventListener('resize', scheduleUpdate)
    if (animationFrame !== null) cancelAnimationFrame(animationFrame)
  })

  return {
    mediaStyle,
    updatePosition
  }
}
