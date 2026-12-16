<script setup lang="ts">
import { ref } from 'vue'
import brochure from '../../assets/CG BROCHURE 2026.pdf'

const isOpen = ref(false)
const isBrochureMenuOpen = ref(false)

const channels = [
  {
    id: 'phone',
    label: 'Gọi điện thoại',
    sublabel: '+84 903 722 771',
    href: 'tel:+84903722771',
    type: 'phone'
  },
  {
    id: 'zalo',
    label: 'Chat Zalo',
    sublabel: 'Tư vấn trực tiếp',
    href: 'https://zalo.me/0903722771',
    type: 'zalo'
  },
  {
    id: 'messenger',
    label: 'Messenger',
    sublabel: 'Châu Giang Food',
    href: 'https://m.me/chaugiangfood',
    type: 'messenger'
  }
] as const

function toggleChannels() {
  isOpen.value = !isOpen.value
  if (!isOpen.value) {
    isBrochureMenuOpen.value = false
  }
}

function toggleBrochureMenu() {
  isBrochureMenuOpen.value = !isBrochureMenuOpen.value
}
</script>

<template>
  <div class="qa-widget">
    <!-- 1. Nhóm kênh liên hệ bung ra khi bấm Hỏi đáp -->
    <Transition name="qa-channels-fade">
      <div v-if="isOpen" class="qa-channels" role="menu" aria-label="Kênh liên hệ nhanh">
        <a
          v-for="item in channels"
          :key="item.id"
          :href="item.href"
          :target="item.type === 'phone' ? undefined : '_blank'"
          :rel="item.type === 'phone' ? undefined : 'noopener noreferrer'"
          class="qa-channel-pill"
          :class="`is-${item.type}`"
          role="menuitem"
        >
          <span class="qa-channel-text">
            <strong>{{ item.label }}</strong>
            <small>{{ item.sublabel }}</small>
          </span>

          <span class="qa-channel-icon" aria-hidden="true">
            <i v-if="item.type === 'phone'" class="bi bi-telephone-fill" />
            <span v-else-if="item.type === 'zalo'" class="zalo-badge">Zalo</span>
            <i v-else class="bi bi-messenger" />
          </span>
        </a>
      </div>
    </Transition>

    <!-- 2. Icon Brochure riêng + Hỏi chọn Xem trước hoặc Tải xuống -->
    <div class="qa-brochure-group">
      <Transition name="qa-channels-fade">
        <div
          v-if="isBrochureMenuOpen"
          class="qa-brochure-popover"
          role="dialog"
          aria-label="Tùy chọn Brochure PDF"
        >
          <div class="qa-brochure-title">CG Brochure 2026</div>
          <div class="qa-brochure-actions">
            <a
              :href="brochure"
              target="_blank"
              rel="noopener noreferrer"
              class="qa-action-btn is-preview"
              @click="isBrochureMenuOpen = false"
            >
              <i class="bi bi-eye-fill" aria-hidden="true" />
              <span>Xem trước</span>
            </a>

            <a
              :href="brochure"
              download="CG-BROCHURE-2026.pdf"
              class="qa-action-btn is-download"
              @click="isBrochureMenuOpen = false"
            >
              <i class="bi bi-download" aria-hidden="true" />
              <span>Tải xuống</span>
            </a>
          </div>
        </div>
      </Transition>

      <button
        type="button"
        class="qa-brochure-fab"
        :class="{ 'is-active': isBrochureMenuOpen }"
        aria-label="Brochure PDF - Xem trước hoặc tải xuống"
        :aria-expanded="isBrochureMenuOpen"
        title="Brochure PDF"
        @click="toggleBrochureMenu"
      >
        <i class="bi bi-file-earmark-pdf-fill" aria-hidden="true" />
      </button>
    </div>

    <!-- 3. Nút viên nang Hỏi đáp chính -->
    <button
      type="button"
      class="qa-fab-pill"
      :class="{ 'is-open': isOpen }"
      aria-label="Mở kênh hỏi đáp"
      :aria-expanded="isOpen"
      @click="toggleChannels"
    >
      <span class="qa-fab-dot" aria-hidden="true">
        <i v-if="!isOpen" class="bi bi-question-lg" />
        <span v-else class="qa-fab-times">×</span>
      </span>
      <span class="qa-fab-label">{{ isOpen ? 'Đóng' : 'Hỏi đáp' }}</span>
    </button>
  </div>
</template>

<style scoped>
.qa-widget {
  --cg-green: #05733b;
  --cg-green-dark: #04592d;
  --cg-lime: #8cc540;
  --cg-ink: #173225;

  position: fixed;
  right: 28px;
  bottom: 28px;
  z-index: 1050;
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 12px;
}

/* Danh sách kênh liên hệ */
.qa-channels {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 10px;
}

.qa-channel-pill {
  display: inline-flex;
  align-items: center;
  gap: 12px;
  padding: 7px 8px 7px 18px;
  border-radius: 999px;
  background: #ffffff;
  border: 1.5px solid #cde4b4;
  color: var(--cg-ink);
  text-decoration: none;
  box-shadow: 0 10px 24px rgba(5, 115, 59, 0.18);
  transition: transform 0.2s ease, box-shadow 0.2s ease, border-color 0.2s ease;
}

.qa-channel-pill:hover {
  transform: translateX(-4px);
  border-color: var(--cg-lime);
  box-shadow: 0 14px 28px rgba(5, 115, 59, 0.26);
}

.qa-channel-text {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  line-height: 1.2;
}

.qa-channel-text strong {
  font-size: 0.92rem;
  font-weight: 800;
  color: var(--cg-green);
}

.qa-channel-text small {
  font-size: 0.76rem;
  font-weight: 600;
  color: #556d60;
}

.qa-channel-icon {
  width: 44px;
  height: 44px;
  border-radius: 999px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  color: #ffffff;
  font-size: 1.2rem;
  flex-shrink: 0;
}

.qa-channel-pill.is-phone .qa-channel-icon {
  background: linear-gradient(135deg, var(--cg-green) 0%, var(--cg-lime) 100%);
}

.qa-channel-pill.is-zalo .qa-channel-icon {
  background: #0068ff;
}

.zalo-badge {
  font-size: 0.78rem;
  font-weight: 900;
  letter-spacing: -0.02em;
}

.qa-channel-pill.is-messenger .qa-channel-icon {
  background: linear-gradient(135deg, #00b2ff 0%, #006aff 55%, #a033ff 100%);
}

/* Cụm icon Brochure riêng + Popover lựa chọn */
.qa-brochure-group {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: flex-end;
}

.qa-brochure-fab {
  width: 52px;
  height: 52px;
  border-radius: 999px;
  border: 2px solid #ffffff;
  background: linear-gradient(135deg, #c62828 0%, #e53935 100%);
  color: #ffffff;
  font-size: 1.35rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 10px 24px rgba(198, 40, 40, 0.3);
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.qa-brochure-fab:hover,
.qa-brochure-fab.is-active {
  transform: translateY(-2px) scale(1.05);
  box-shadow: 0 14px 28px rgba(198, 40, 40, 0.38);
}

.qa-brochure-popover {
  position: absolute;
  right: 62px;
  bottom: 0;
  width: 224px;
  padding: 12px;
  border-radius: 16px;
  background: #ffffff;
  border: 1.5px solid #cde4b4;
  box-shadow: 0 14px 32px rgba(5, 115, 59, 0.2);
}

.qa-brochure-title {
  font-size: 0.84rem;
  font-weight: 800;
  color: var(--cg-ink);
  margin-bottom: 8px;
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
  gap: 5px;
  padding: 8px 10px;
  border-radius: 10px;
  font-size: 0.8rem;
  font-weight: 700;
  text-decoration: none;
  transition: background-color 0.18s ease, color 0.18s ease, transform 0.18s ease;
}

.qa-action-btn.is-preview {
  background: var(--cg-green);
  color: #ffffff;
}

.qa-action-btn.is-preview:hover {
  background: var(--cg-green-dark);
  color: #ffffff;
}

.qa-action-btn.is-download {
  background: #f2f8ec;
  color: var(--cg-green);
  border: 1px solid #b9dc96;
}

.qa-action-btn.is-download:hover {
  background: #e3f2d5;
  color: var(--cg-green-dark);
}

/* Nút viên nang Hỏi đáp chính */
.qa-fab-pill {
  display: inline-flex;
  align-items: center;
  gap: 14px;
  padding: 10px 26px 10px 10px;
  border: 2px solid var(--cg-lime);
  border-radius: 999px;
  background: linear-gradient(135deg, var(--cg-green) 0%, #0a8a47 100%);
  color: #ffffff;
  font-weight: 800;
  font-size: 1.08rem;
  letter-spacing: 0.02em;
  line-height: 1;
  cursor: pointer;
  box-shadow: 0 12px 28px rgba(5, 115, 59, 0.32);
  transition: transform 0.2s ease, box-shadow 0.2s ease, background 0.2s ease;
}

.qa-fab-pill:hover {
  transform: translateY(-2px) scale(1.02);
  box-shadow: 0 16px 34px rgba(5, 115, 59, 0.38);
}

.qa-fab-pill.is-open {
  background: var(--cg-green-dark);
}

.qa-fab-dot {
  width: 48px;
  height: 48px;
  border-radius: 999px;
  background: var(--cg-lime);
  color: var(--cg-ink);
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.45rem;
  font-weight: 800;
  flex-shrink: 0;
}

.qa-fab-times {
  font-size: 1.65rem;
  line-height: 1;
}

/* Hiệu ứng bung mở */
.qa-channels-fade-enter-active,
.qa-channels-fade-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}

.qa-channels-fade-enter-from,
.qa-channels-fade-leave-to {
  opacity: 0;
  transform: translateY(10px) scale(0.96);
}
</style>