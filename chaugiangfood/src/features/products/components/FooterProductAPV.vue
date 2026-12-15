<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
const { t } = useI18n()
const videoId = 'lYsEiGUrlJY'
const playerHostRef = ref<HTMLDivElement | null>(null)
const isPlaying = ref(false)
const isReady = ref(false)

let ytPlayer: {
  playVideo: () => void
  pauseVideo: () => void
  destroy: () => void
} | null = null

const toggleLabel = computed(() => (isPlaying.value ? '❚❚ Tạm dừng' : '▶ Tiếp tục'))

function loadYouTubeIframeApi(): Promise<void> {
  return new Promise((resolve) => {
    const win = window as unknown as {
      YT?: { Player?: unknown }
      onYouTubeIframeAPIReady?: () => void
    }

    if (win.YT?.Player) {
      resolve()
      return
    }

    const existingScript = document.querySelector('script[src="https://www.youtube.com/iframe_api"]')
    if (!existingScript) {
      const script = document.createElement('script')
      script.src = 'https://www.youtube.com/iframe_api'
      document.head.appendChild(script)
    }

    const previousReady = win.onYouTubeIframeAPIReady
    win.onYouTubeIframeAPIReady = () => {
      previousReady?.()
      resolve()
    }
  })
}

async function setupPlayer() {
  await loadYouTubeIframeApi()
  if (!playerHostRef.value) return

  const win = window as unknown as {
    YT: {
      Player: new (
        element: HTMLElement,
        options: {
          videoId: string
          playerVars: Record<string, number | string>
          events: {
            onReady: () => void
            onStateChange: (event: { data: number }) => void
          }
        }
      ) => typeof ytPlayer
      PlayerState: {
        PLAYING: number
        PAUSED: number
      }
    }
  }

  ytPlayer = new win.YT.Player(playerHostRef.value, {
    videoId,
    playerVars: {
      autoplay: 1,
      mute: 1,
      controls: 0,
      disablekb: 1,
      rel: 0,
      modestbranding: 1,
      playsinline: 1
    },
    events: {
      onReady: () => {
        isReady.value = true
        ytPlayer?.playVideo()
      },
      onStateChange: (event) => {
        if (event.data === win.YT.PlayerState.PLAYING) {
          isPlaying.value = true
        } else if (event.data === win.YT.PlayerState.PAUSED) {
          isPlaying.value = false
        }
      }
    }
  })
}

function togglePlayPause() {
  if (!ytPlayer || !isReady.value) return
  if (isPlaying.value) {
    ytPlayer.pauseVideo()
  } else {
    ytPlayer.playVideo()
  }
}

onMounted(() => {
  void setupPlayer()
})

onUnmounted(() => {
  ytPlayer?.destroy()
  ytPlayer = null
})
</script>

<template>
  <section class="footer-product-section">
    <div class="container">
      <div class="footer-product">
        <div class="footer-product-content">
          <h1 class="partner-headline">{{ t('footer.companyName') }}</h1>
          <h2 class="company-title">{{ t('footer.companyTagline') }}</h2>
          <p class="company-paragraph">{{ t('footer.companyP1') }}<br />{{ t('footer.companyP2') }}<br />{{
            t('footer.companyP3') }}<br />{{ t('footer.companyP4') }}<br />{{ t('footer.companyP5') }}<br />{{
              t('footer.companyP6') }}</p>
        </div>

        <div class="footer-product-media">
          <div ref="playerHostRef" class="footer-product-video"
            aria-label="060626 | GROUNDBREAKING CEREMONY THE NEW FACTORY OF CHAU GIANG CO LTD."></div>

          <div class="footer-product-blocker" @click="togglePlayPause"></div>

          <button type="button" class="footer-product-toggle"
            :aria-label="isPlaying ? 'Tạm dừng video' : 'Tiếp tục phát video'" @click="togglePlayPause">
            {{ toggleLabel }}
          </button>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.footer-product-section {
  padding: 2.5rem 0;
  color: #23332a;
}

.footer-product {
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1.75rem;
}

.footer-product-media {
  position: relative;
  width: 100%;
  max-width: 1440px;  
  margin: 0 auto;
  aspect-ratio: 16 / 9;
  overflow: hidden;
  border-radius: 14px;
  background: #000;
}

.footer-product-content {
  width: min(100%, 1280px);
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
  gap: 0.4rem;
  padding-bottom: 1.75rem;
}

.company-title {
  margin: 0 0 1.35rem;
  color: #05733b;
  font-size: clamp(1.2rem, 2vw, 1.65rem);
  font-weight: 500;
  line-height: 1.35;
  letter-spacing: 0;
  text-transform: none;
  text-align: center;
}

.partner-headline {
  margin: 0 0 0.35rem;
  color: #05733b;
  font-size: clamp(1.65rem, 2.8vw, 2.35rem);
  font-weight: 700;
  line-height: 1.25;
  text-align: center;
}

.company-paragraph {
  width: 100%;
  max-width: 1280px;
  padding: 0;
  margin: 0 0 0.85rem;
  color: #111111;
  font-family: var(--font-sans);
  font-size: clamp(0.7rem, 0.892vw, 0.92rem);
  font-weight: 400;
  line-height: 2.5;
  text-align: center;
  transform: none;
}

.company-paragraph:last-child {
  margin-bottom: 0;
}

.footer-product-media {
  position: relative;
  width: 100%;
  aspect-ratio: 16 / 9;
  overflow: hidden;
  border-radius: 14px;
  background: #000;
}

.footer-product-media :deep(iframe),
.footer-product-video {
  display: block;
  width: 100%;
  height: 100%;
  border: 0;
}

.footer-product-blocker {
  position: absolute;
  inset: 0;
  z-index: 2;
  background: transparent;
  cursor: pointer;
}

.footer-product-toggle {
  position: absolute;
  left: 16px;
  bottom: 16px;
  z-index: 3;
  padding: 8px 16px;
  border: 1px solid rgba(255, 255, 255, 0.35);
  border-radius: 999px;
  background: rgba(14, 18, 16, 0.85);
  color: #ffffff;
  font-size: 0.9rem;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.2s ease, transform 0.2s ease;
}

.footer-product-toggle:hover {
  background: #08733c;
  transform: translateY(-1px);
}
</style>