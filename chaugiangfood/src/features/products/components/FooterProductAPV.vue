<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'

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
          <h1 class="partner-headline">Chau Giang Food Processing Trade</h1>
          <h2 class="company-title">A trusted partner for 100+ global brands</h2>

          <p class="company-paragraph">
            Established in 1990, Chau Giang Food Processing Trade Co Ltd., has grown into a trusted beverage
            manufacturer in Vietnam.<br /> We carefully select premium-quality ingredients and apply modern production
            processes to ensure the highest standards in every product. Our portfolio includes pure coconut water,
            coconut water with pulp, fruit-infused coconut beverages, coconut milk, and a wide range of refreshing
            drinks.
            <br />
            With a team of experienced technicians, Chau Giang effectively handles and optimizes all production
            processes, ensuring consistent quality and efficiency. We continuously optimize costs across production,
            sales, and marketing to offer the most competitive pricing to our partners.
            <br />
            Chau Giang’s products are known for their natural taste and rich nutritional value, delivering a refreshing
            and enjoyable drinking experience. In addition, we are committed to providing the best service, including
            fast shipment, flexible payment terms, and attractive incentives for bulk orders.
            <br />
            Beyond the domestic market, Chau Giang Beverage has expanded globally, supplying to various countries and
            regions. We offer flexible solutions for both bulk purchasing and wholesale distribution through a strong
            international network.
            <br />More than a reliable OEM &amp; ODM partner, Chau Giang Beverage is ready to support
            you in building and growing your own beverage brand.
          </p>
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
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1.75rem;
}

.footer-product-content {
  width: min(100%, 1300px);
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.company-title {
  margin: 0 0 1.5rem;
  color: #08733c;
  font-size: clamp(1.35rem, 2.2vw, 1.9rem);
  font-weight: 700;
  line-height: 1.25;
  letter-spacing: 0.04em;
  text-transform: uppercase;
}

.partner-headline {
  margin: 0 0 1.15rem;
  color: #1e3928;
  font-size: clamp(1.5rem, 2.6vw, 2.2rem);
  font-weight: 700;
  line-height: 1.25;
}

.company-paragraph {
  padding: 4rem 0 5rem;
  margin: 0 0 1.25rem;
  color: #000;
  font-family: var(--font-sans);
  font-size: 16px;
  font-weight: 400;
  line-height: 40px;
  transform: scale(1, 1.25);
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