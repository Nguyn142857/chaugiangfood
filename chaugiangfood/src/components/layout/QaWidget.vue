<script setup lang="ts">
import { ref } from 'vue'

const isOpen = ref(false)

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
}
</script>

<template>
  <div class="qa-widget">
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
            <!-- Icon Điện thoại -->
            <i v-if="item.type === 'phone'" class="bi bi-telephone-fill" />

            <!-- Icon Zalo -->
            <span v-else-if="item.type === 'zalo'" class="zalo-badge">Zalo</span>

            <!-- Icon Messenger -->
            <i v-else class="bi bi-messenger" />
          </span>
        </a>
      </div>
    </Transition>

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
  gap: 14px;
}

/* Danh sách 3 nút kênh liên hệ */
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

/* Nút viên nang chính */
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
  transform: translateY(12px) scale(0.95);
}
</style>