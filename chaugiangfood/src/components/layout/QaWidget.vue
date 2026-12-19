<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue'
import brochure from '../../assets/CG BROCHURE 2026.pdf'
import Iconcoconut from '../../assets/Products/coconut 490ml.png'
function openCatalog() {
  window.open('https://heyzine.com/flip-book/de91f528c2.html', '_blank', 'noopener,noreferrer')
}
const isOpen = ref(false)
const isBrochureMenuOpen = ref(false)
const widgetRef = ref<HTMLElement | null>(null)

const channels = [
  {
    id: 'messenger',
    label: 'Messenger',
    sublabel: 'Châu Giang Food',
    href: 'https://m.me/chaugiangfood',
    type: 'messenger'
  },
  {
    id: 'zalo',
    label: 'Chat Zalo',
    sublabel: 'Tư vấn trực tiếp',
    href: 'https://zalo.me/0903722771',
    type: 'zalo'
  },
  {
    id: 'phone',
    label: 'Gọi điện thoại',
    sublabel: '+84 903 722 771',
    href: 'tel:+84903722771',
    type: 'phone'
  }
] as const

function toggleChannels() {
  isOpen.value = !isOpen.value
  if (isOpen.value) isBrochureMenuOpen.value = false
}

function toggleBrochureMenu() {
  isBrochureMenuOpen.value = !isBrochureMenuOpen.value
  if (isBrochureMenuOpen.value) isOpen.value = false
}

function closeAll() {
  isOpen.value = false
  isBrochureMenuOpen.value = false
}

function handleOutsideClick(event: MouseEvent) {
  const target = event.target as Node | null
  if (widgetRef.value && target && !widgetRef.value.contains(target)) {
    closeAll()
  }
}

function handleKeydown(event: KeyboardEvent) {
  if (event.key === 'Escape') closeAll()
}

onMounted(() => {
  document.addEventListener('click', handleOutsideClick)
  document.addEventListener('keydown', handleKeydown)
})

onUnmounted(() => {
  document.removeEventListener('click', handleOutsideClick)
  document.removeEventListener('keydown', handleKeydown)
})
</script>

<template>
  <div ref="widgetRef" class="qa-widget">
    <!-- 1. Danh sách kênh liên hệ (bung lên trên nút chính) -->
    <Transition name="qa-stagger">
      <div v-if="isOpen" class="qa-channels" role="menu" aria-label="Kênh liên hệ nhanh">
        <a v-for="(item, index) in channels" :key="item.id" :href="item.href"
          :target="item.type === 'phone' ? undefined : '_blank'"
          :rel="item.type === 'phone' ? undefined : 'noopener noreferrer'" class="qa-channel-card"
          :class="`is-${item.type}`" :style="{ '--i': index }" role="menuitem" @click="closeAll">
          <span class="qa-channel-icon" aria-hidden="true">
            <i v-if="item.type === 'phone'" class="bi bi-telephone-fill" />
            <span v-else-if="item.type === 'zalo'" class="zalo-badge">Zalo</span>
            <i v-else class="bi bi-messenger" />
          </span>
          <span class="qa-channel-text">
            <strong>{{ item.label }}</strong>
            <small>{{ item.sublabel }}</small>
          </span>
          <i class="bi bi-chevron-right qa-channel-arrow" aria-hidden="true" />
        </a>
      </div>
    </Transition>

    <!-- 2. Brochure popover + FAB phụ -->
    <div class="qa-brochure-group">
      <button type="button" class="qa-brochure-fab" :class="{ 'is-active': isBrochureMenuOpen }"
        aria-label="Brochure PDF - Xem trước hoặc tải xuống" :aria-expanded="isBrochureMenuOpen" title="Brochure PDF"
        @click="toggleBrochureMenu">
        <i class="bi bi-file-earmark-pdf-fill" aria-hidden="true" />
        <span class="qa-brochure-pulse" aria-hidden="true" />
      </button>

      <Transition name="qa-popover">
        <div v-if="isBrochureMenuOpen" class="qa-brochure-popover" role="dialog" aria-label="Tùy chọn Brochure PDF">
          <div class="qa-brochure-head">
            <span class="qa-brochure-badge">PDF</span>
            <div class="qa-brochure-meta">
              <strong>CG Brochure 2026</strong>
              <small>Chọn cách mở tài liệu</small>
            </div>
            <button type="button" class="qa-brochure-close" aria-label="Đóng" @click="closeAll">
              <i class="bi bi-x-lg" aria-hidden="true" />
            </button>
          </div>

          <div class="qa-brochure-actions">
            <a :href="brochure" download="CG-BROCHURE-2026.pdf" class="qa-action-btn is-download" @click="closeAll">
              <i class="bi bi-download" aria-hidden="true" />
              <span>Tải xuống</span>
            </a>
            <a :href="brochure" target="_blank" rel="noopener noreferrer" class="qa-action-btn is-preview"
              @click="closeAll">
              <i class="bi bi-eye-fill" aria-hidden="true" />
              <span>Xem trước</span>
            </a>
          </div>
        </div>
      </Transition>
    </div>

    <!-- 3. FAB chính Hỏi đáp + Icon bên phải (nằm dưới cùng bên trái) -->
    <div class="qa-main-row">
      <button type="button" class="qa-fab" :class="{ 'is-open': isOpen }" aria-label="Mở kênh hỏi đáp"
        :aria-expanded="isOpen" @click="toggleChannels">
        <span class="qa-fab-ring" aria-hidden="true" />
        <span class="qa-fab-icon" aria-hidden="true">
          <Transition name="qa-icon" mode="out-in">
            <i v-if="!isOpen" key="q" class="bi bi-chat-dots-fill" />
            <i v-else key="x" class="bi bi-x-lg" />
          </Transition>
        </span>
        <span class="qa-fab-badge" aria-hidden="true" />
        <span class="qa-fab-label">{{ isOpen ? 'Đóng' : 'Hỏi đáp' }}</span>
      </button>
    </div>
  </div>

  <!-- 4. Icon Coconut cố định góc dưới phải: không khung/viền, chỉ động lắc -->
  <button type="button" class="qa-coconut-right" aria-label="Coconut 490ml - Xem Catalog" title="Coconut 490ml"
    @click="openCatalog">
    <img :src="Iconcoconut" alt="Coconut 490ml" class="qa-coconut-img" />
  </button>
</template>

<style scoped>
.qa-widget {
  --cg-green: #05733b;
  --cg-green-mid: #0a8a47;
  --cg-green-dark: #04542b;
  --cg-lime: #8cc540;
  --cg-lime-soft: #eef7e3;
  --cg-border: #d6e7c2;
  --cg-ink: #173225;
  --cg-muted: #5b7466;
  --cg-surface: #ffffff;

  position: fixed;
  left: 24px;
  right: auto;
  bottom: 24px;
  top: auto;
  z-index: 1050;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 14px;
  font-family: inherit;
}

.qa-main-row {
  display: inline-flex;
  align-items: center;
  gap: 10px;
}

/* ============ ICON THÊM BÊN PHẢI ============ */
.qa-right-fab {
  position: relative;
  width: 44px;
  height: 44px;
  border-radius: 999px;
  border: 1.5px solid var(--cg-border);
  background: var(--cg-surface);
  color: var(--cg-green);
  font-size: 1.1rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 8px 20px rgba(5, 115, 59, 0.14);
  transition: transform 0.2s ease, background 0.2s ease, color 0.2s ease, border-color 0.2s ease;
}

.qa-right-fab:hover {
  transform: translateY(-2px);
  background: linear-gradient(135deg, var(--cg-green) 0%, var(--cg-green-mid) 100%);
  border-color: var(--cg-lime);
  color: #fff;
}

.qa-right-tooltip {
  position: absolute;
  left: calc(100% + 10px);
  top: 50%;
  transform: translateY(-50%) translateX(-6px);
  padding: 5px 10px;
  border-radius: 8px;
  background: var(--cg-ink);
  color: #fff;
  font-size: 0.76rem;
  font-weight: 700;
  white-space: nowrap;
  opacity: 0;
  pointer-events: none;
  transition: opacity 0.2s ease, transform 0.2s ease;
  box-shadow: 0 6px 14px rgba(0, 0, 0, 0.16);
}

.qa-right-tooltip::after {
  content: '';
  position: absolute;
  left: -4px;
  top: 50%;
  width: 8px;
  height: 8px;
  background: var(--cg-ink);
  transform: translateY(-50%) rotate(45deg);
}

.qa-right-fab:hover .qa-right-tooltip,
.qa-right-fab:focus-visible .qa-right-tooltip {
  opacity: 1;
  transform: translateY(-50%) translateX(0);
}

/* ============ CHANNEL CARDS ============ */
.qa-channels {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 10px;
}

.qa-channel-card {
  display: inline-flex;
  align-items: center;
  gap: 12px;
  padding: 10px 14px 10px 12px;
  border-radius: 16px;
  background: var(--cg-surface);
  border: 1px solid var(--cg-border);
  color: var(--cg-ink);
  text-decoration: none;
  box-shadow: 0 8px 24px rgba(5, 115, 59, 0.12);
  transition: transform 0.22s cubic-bezier(0.2, 0.8, 0.2, 1),
    box-shadow 0.22s ease,
    border-color 0.22s ease;
  will-change: transform;
}

.qa-channel-card:hover {
  transform: translateX(6px);
  border-color: var(--cg-lime);
  box-shadow: 0 14px 30px rgba(5, 115, 59, 0.22);
}

.qa-channel-icon {
  width: 40px;
  height: 40px;
  border-radius: 12px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 1.1rem;
  flex-shrink: 0;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.14);
}

.qa-channel-card.is-phone .qa-channel-icon {
  background: linear-gradient(135deg, var(--cg-green) 0%, var(--cg-lime) 100%);
}

.qa-channel-card.is-zalo .qa-channel-icon {
  background: linear-gradient(135deg, #0a84ff 0%, #0055cc 100%);
}

.zalo-badge {
  font-size: 0.72rem;
  font-weight: 900;
  letter-spacing: -0.02em;
}

.qa-channel-card.is-messenger .qa-channel-icon {
  background: linear-gradient(135deg, #00b2ff 0%, #006aff 55%, #9b35ff 100%);
}

.qa-channel-text {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  line-height: 1.25;
  min-width: 0;
}

.qa-channel-text strong {
  font-size: 0.88rem;
  font-weight: 800;
  color: var(--cg-ink);
  white-space: nowrap;
}

.qa-channel-text small {
  font-size: 0.74rem;
  font-weight: 600;
  color: var(--cg-muted);
  white-space: nowrap;
}

.qa-channel-arrow {
  font-size: 0.75rem;
  color: var(--cg-muted);
  opacity: 0;
  transform: translateX(-4px);
  transition: opacity 0.2s ease, transform 0.2s ease;
  margin-left: 2px;
}

.qa-channel-card:hover .qa-channel-arrow {
  opacity: 1;
  transform: translateX(0);
}

/* Stagger reveal */
.qa-stagger-enter-active {
  transition: opacity 0.25s ease;
}

.qa-stagger-leave-active {
  transition: opacity 0.18s ease;
}

.qa-stagger-enter-from,
.qa-stagger-leave-to {
  opacity: 0;
}

.qa-stagger-enter-active .qa-channel-card {
  animation: qa-card-in 0.32s cubic-bezier(0.2, 0.8, 0.2, 1) backwards;
  animation-delay: calc(var(--i) * 55ms);
}

@keyframes qa-card-in {
  from {
    opacity: 0;
    transform: translateY(12px) scale(0.94);
  }

  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

/* ============ BROCHURE ============ */
.qa-brochure-group {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
}

.qa-brochure-fab {
  position: relative;
  width: 46px;
  height: 46px;
  border-radius: 14px;
  border: 1px solid var(--cg-border);
  background: var(--cg-surface);
  color: #c62828;
  font-size: 1.15rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 8px 22px rgba(5, 115, 59, 0.14);
  transition: transform 0.2s ease, box-shadow 0.2s ease,
    background 0.2s ease, color 0.2s ease, border-color 0.2s ease;
}

.qa-brochure-fab:hover,
.qa-brochure-fab.is-active {
  transform: translateY(-2px);
  background: linear-gradient(135deg, #c62828 0%, #e53935 100%);
  border-color: transparent;
  color: #fff;
  box-shadow: 0 12px 26px rgba(198, 40, 40, 0.32);
}

.qa-brochure-pulse {
  position: absolute;
  inset: -4px;
  border-radius: 16px;
  border: 2px solid rgba(198, 40, 40, 0.35);
  opacity: 0;
  pointer-events: none;
  animation: qa-pulse 2.4s ease-out infinite;
}

@keyframes qa-pulse {
  0% {
    opacity: 0.7;
    transform: scale(0.92);
  }

  70% {
    opacity: 0;
    transform: scale(1.15);
  }

  100% {
    opacity: 0;
    transform: scale(1.15);
  }
}

.qa-brochure-popover {
  position: absolute;
  left: 58px;
  right: auto;
  bottom: -6px;
  top: auto;
  width: 252px;
  padding: 14px;
  border-radius: 18px;
  background: rgba(255, 255, 255, 0.98);
  backdrop-filter: blur(12px);
  border: 1px solid var(--cg-border);
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.2);
}

.qa-brochure-popover::after {
  content: '';
  position: absolute;
  left: -7px;
  right: auto;
  bottom: 18px;
  top: auto;
  width: 14px;
  height: 14px;
  background: rgba(255, 255, 255, 0.98);
  border-left: 1px solid var(--cg-border);
  border-bottom: 1px solid var(--cg-border);
  transform: rotate(45deg);
  border-radius: 2px;
}

.qa-brochure-head {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
}

.qa-brochure-badge {
  padding: 5px 8px;
  border-radius: 8px;
  background: #fdecec;
  color: #c62828;
  font-size: 0.68rem;
  font-weight: 900;
  letter-spacing: 0.05em;
  flex-shrink: 0;
}

.qa-brochure-meta {
  display: flex;
  flex-direction: column;
  line-height: 1.2;
  flex: 1;
  min-width: 0;
}

.qa-brochure-meta strong {
  font-size: 0.85rem;
  font-weight: 800;
  color: var(--cg-ink);
}

.qa-brochure-meta small {
  font-size: 0.72rem;
  font-weight: 600;
  color: var(--cg-muted);
}

.qa-brochure-close {
  width: 26px;
  height: 26px;
  border-radius: 8px;
  border: none;
  background: transparent;
  color: var(--cg-muted);
  font-size: 0.7rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: background 0.18s ease, color 0.18s ease;
}

.qa-brochure-close:hover {
  background: var(--cg-lime-soft);
  color: var(--cg-ink);
}

.qa-brochure-actions {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}

.qa-action-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 9px 10px;
  border-radius: 12px;
  font-size: 0.78rem;
  font-weight: 700;
  text-decoration: none;
  transition: transform 0.18s ease, background 0.18s ease,
    color 0.18s ease, border-color 0.18s ease;
}

.qa-action-btn:hover {
  transform: translateY(-1px);
}

.qa-action-btn.is-preview {
  background: linear-gradient(135deg, #05733b 0%, #0a8a47 100%);
  color: #fff;
  box-shadow: 0 4px 12px rgba(5, 115, 59, 0.24);
}

.qa-action-btn.is-preview:hover {
  background: #04542b;
}

.qa-action-btn.is-download {
  background: #eef7e3;
  color: #05733b;
  border: 1px solid #d6e7c2;
}

.qa-action-btn.is-download:hover {
  background: #e1f2cd;
  border-color: #8cc540;
  color: #04542b;
}

/* ============ MAIN FAB ============ */
.qa-fab {
  position: relative;
  width: 56px;
  height: 56px;
  padding: 0;
  border: none;
  border-radius: 999px;
  background: linear-gradient(135deg, #05733b 0%, #0a8a47 100%);
  color: #fff;
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  box-shadow:
    0 10px 26px rgba(5, 115, 59, 0.35),
    0 2px 6px rgba(5, 115, 59, 0.2);
  transition: transform 0.25s cubic-bezier(0.2, 0.8, 0.2, 1),
    box-shadow 0.25s ease, background 0.25s ease;
  will-change: transform;
}

.qa-fab:hover {
  transform: translateY(-3px) scale(1.04);
  box-shadow:
    0 16px 34px rgba(5, 115, 59, 0.42),
    0 4px 10px rgba(5, 115, 59, 0.24);
}

.qa-fab:active {
  transform: translateY(-1px) scale(0.98);
}

.qa-fab.is-open {
  background: linear-gradient(135deg, #04542b 0%, #05733b 100%);
}

.qa-fab-icon {
  position: relative;
  z-index: 2;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.35rem;
  line-height: 1;
}

.qa-fab-ring {
  position: absolute;
  inset: 0;
  border-radius: 999px;
  border: 2px solid #8cc540;
  opacity: 0;
  pointer-events: none;
  animation: qa-fab-pulse 2.6s ease-out infinite;
}

.qa-fab.is-open .qa-fab-ring {
  animation: none;
  opacity: 0;
}

@keyframes qa-fab-pulse {
  0% {
    opacity: 0.55;
    transform: scale(1);
  }

  70% {
    opacity: 0;
    transform: scale(1.45);
  }

  100% {
    opacity: 0;
    transform: scale(1.45);
  }
}

.qa-fab-badge {
  position: absolute;
  top: 4px;
  right: 4px;
  width: 12px;
  height: 12px;
  border-radius: 999px;
  background: #8cc540;
  border: 2px solid #fff;
  box-shadow: 0 0 0 0 rgba(140, 197, 64, 0.6);
  animation: qa-badge-blink 2s ease-in-out infinite;
  z-index: 3;
}

.qa-fab.is-open .qa-fab-badge {
  opacity: 0;
  animation: none;
}

@keyframes qa-badge-blink {

  0%,
  100% {
    box-shadow: 0 0 0 0 rgba(140, 197, 64, 0.6);
  }

  50% {
    box-shadow: 0 0 0 6px rgba(140, 197, 64, 0);
  }
}

.qa-fab-label {
  position: absolute;
  left: calc(100% + 12px);
  right: auto;
  top: 50%;
  transform: translateY(-50%) translateX(-8px);
  padding: 7px 12px;
  border-radius: 10px;
  background: #173225;
  color: #fff;
  font-size: 0.82rem;
  font-weight: 700;
  white-space: nowrap;
  opacity: 0;
  pointer-events: none;
  transition: opacity 0.2s ease, transform 0.2s ease;
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.18);
  z-index: 4;
}

.qa-fab-label::after {
  content: '';
  position: absolute;
  left: -5px;
  right: auto;
  top: 50%;
  width: 10px;
  height: 10px;
  background: #173225;
  transform: translateY(-50%) rotate(45deg);
  border-radius: 2px;
}

.qa-fab:hover .qa-fab-label,
.qa-fab:focus-visible .qa-fab-label {
  opacity: 1;
  transform: translateY(-50%) translateX(0);
}

.qa-fab.is-open .qa-fab-label {
  background: #04542b;
}

.qa-fab.is-open .qa-fab-label::after {
  background: #04542b;
}

.qa-icon-enter-active,
.qa-icon-leave-active {
  transition: opacity 0.16s ease, transform 0.18s ease;
}

.qa-icon-enter-from,
.qa-icon-leave-to {
  opacity: 0;
  transform: rotate(-90deg) scale(0.6);
}

.qa-popover-enter-active,
.qa-popover-leave-active {
  transition: opacity 0.18s ease, transform 0.18s ease;
}

.qa-popover-enter-from,
.qa-popover-leave-to {
  opacity: 0;
  transform: translateX(-8px) scale(0.96);
}

/* ============ ICON COCONUT CỐ ĐỊNH GÓC PHẢI (LẮC + VÒNG TRÒN ĐẬP NHỊP) ============ */
.qa-coconut-right {
  position: fixed;
  right: 24px;
  bottom: 24px;
  top: auto;
  left: auto;
  z-index: 1050;
  padding: 0;
  margin: 0;
  border: none;
  outline: none;
  background: transparent;
  box-shadow: none;
  border-radius: 0;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transform-origin: center bottom;
  will-change: transform;
  animation: qa-coconut-sway 2.4s ease-in-out infinite;
  transition: transform 0.2s ease, filter 0.2s ease;
}

.qa-coconut-right::after {
  content: '';
  position: absolute;
  top: 50%;
  left: 50%;
  width: var(--qa-coconut-ring, 104px);
  height: var(--qa-coconut-ring, 104px);
  border-radius: 50%;
  border: 2.5px solid rgba(140, 197, 64, 0.85);
  pointer-events: none;
  z-index: 0;
  animation: qa-circle-beat 1.2s ease-out infinite;
}

.qa-coconut-right:hover {
  animation-play-state: paused;
  transform: scale(1.06);
  filter: drop-shadow(0 8px 16px rgba(5, 115, 59, 0.25));
}

.qa-coconut-right:hover::after {
  animation-play-state: paused;
}

.qa-coconut-img {
  position: relative;
  z-index: 1;
  width: 72px;
  max-height: 112px;
  height: auto;
  object-fit: contain;
  display: block;
  pointer-events: none;
  user-select: none;
}

@keyframes qa-coconut-sway {

  0%,
  100% {
    transform: rotate(-9deg) translateY(0);
  }

  25% {
    transform: rotate(10deg) translateY(-3px);
  }

  50% {
    transform: rotate(-7deg) translateY(0);
  }

  75% {
    transform: rotate(8deg) translateY(-2px);
  }
}

@keyframes qa-circle-beat {
  0% {
    opacity: 0.9;
    transform: translate(-50%, -50%) scale(0.92);
    border-color: rgba(140, 197, 64, 0.9);
  }

  50% {
    opacity: 0.45;
    transform: translate(-50%, -50%) scale(1.14);
    border-color: rgba(5, 115, 59, 0.55);
  }

  100% {
    opacity: 0;
    transform: translate(-50%, -50%) scale(1.28);
    border-color: rgba(140, 197, 64, 0);
  }
}

/* ============ MOBILE ============ */
@media (max-width: 575.98px) {
  .qa-widget {
    left: 16px;
    right: auto;
    bottom: 16px;
    top: auto;
    gap: 10px;
  }

  .qa-brochure-popover {
    position: fixed;
    left: 16px;
    right: 16px;
    bottom: 148px;
    top: auto;
    width: auto;
  }

  .qa-brochure-popover::after {
    display: none;
  }

  .qa-fab {
    width: 52px;
    height: 52px;
  }

  .qa-fab-icon {
    font-size: 1.25rem;
  }

  .qa-fab-label {
    position: absolute;
    left: 50%;
    right: auto;
    top: calc(100% + 6px);
    transform: translateX(-50%);
    padding: 3px 8px;
    font-size: 0.68rem;
    border-radius: 6px;
    opacity: 1;
    background: #173225;
  }

  .qa-fab-label::after {
    display: none;
  }

  .qa-fab:hover .qa-fab-label,
  .qa-fab:focus-visible .qa-fab-label {
    transform: translateX(-50%);
  }

  .qa-brochure-fab {
    width: 42px;
    height: 42px;
    font-size: 1.05rem;
  }

  .qa-right-fab {
    width: 40px;
    height: 40px;
    font-size: 1rem;
  }

  .qa-right-tooltip {
    display: none;
  }

  .qa-channel-card {
    padding: 8px 14px 8px 10px;
  }

  .qa-channel-icon {
    width: 36px;
    height: 36px;
    border-radius: 10px;
  }

  .qa-channel-text strong {
    font-size: 0.84rem;
  }

  .qa-channel-text small {
    font-size: 0.7rem;
  }

  .qa-coconut-right {
    right: 16px;
    bottom: 16px;
    --qa-coconut-ring: 72px;
  }

  .qa-coconut-img {
    width: 44px;
    max-height: 68px;
  }
}
/* Người dùng bật "giảm chuyển động": dừng hiệu ứng lắc và vòng tròn chạy liên tục */
@media (prefers-reduced-motion: reduce) {
  .qa-coconut-right,
  .qa-coconut-right::after {
    animation: none;
  }
}
</style>