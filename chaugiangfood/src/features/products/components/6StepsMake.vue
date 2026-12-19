<script setup lang="ts">
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Steps6 from '../../../assets/social image - square/Quy-trình-sản-xuất.png'

interface StepItem {
  number: number
  title: string
  description: string
}

const { t } = useI18n()

const parseStep = (raw: string) => {
  const idx = raw.indexOf(':')
  if (idx === -1) return { title: raw, description: '' }
  return {
    title: raw.slice(0, idx).trim(),
    description: raw.slice(idx + 1).trim(),
  }
}

const steps = computed<StepItem[]>(() =>
  [1, 2, 3, 4, 5, 6].map((num) => {
    const parsed = parseStep(t(`step6.stepNumber${num}`))
    return {
      number: num,
      title: parsed.title,
      description: parsed.description,
    }
  })
)
</script>

<template>
  <section class="steps-section">
    <div class="steps-wrapper">
      <div class="row align-items-center g-4 g-xl-5">
        <!-- Cột trái: Tiêu đề + 6 bước -->
        <div class="col-12 col-xl-5">
          <div class="steps6-content">
            <h2 class="steps-title mb-0">
              {{ t('step6.subtitle') }}<br />
              {{ t('step6.title6') }}
            </h2>

            <ol class="steps-list list-unstyled mb-0">
              <li v-for="step in steps" :key="step.number" class="step-item">
                <span class="step-num">{{ step.number }}.</span>
                <span class="step-body">
                  <strong>{{ step.title }}:</strong> {{ step.description }}
                </span>
              </li>
            </ol>
          </div>
        </div>

        <!-- Cột phải: Hình ảnh sơ đồ quy trình -->
        <div class="col-12 col-xl-7">
          <div class="steps-img-box">
            <img loading="lazy" decoding="async" :src="Steps6" :alt="`${t('step6.subtitle')} ${t('step6.title6')}`" class="steps-image" />
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.steps-section {
  max-width: 1440px;
  margin: 0 auto;
  background-color: #ffffff;
  overflow: hidden;
}

.steps-wrapper {
  width: 100%;
  margin: 0 auto;
}

.steps6-content {
  width: 100%;
  max-width: 814px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-start;
  gap: 2rem;
  text-align: left;
}

.steps-title {
  color: #05733b;
  font-family: var(--font-sans);
  font-size: clamp(2rem, 2.5vw, 2.5rem);
  font-weight: 700;
  line-height: 1.4;
}

.steps-list {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  width: 100%;
}

.step-item {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  color: #000000;
  font-family: var(--font-sans);
  font-size: clamp(1.05rem, 1.25vw, 1.3rem);
  line-height: 1.55;
}

.step-num {
  flex-shrink: 0;
  min-width: 24px;
  font-weight: 600;
}

.step-body {
  flex: 1;
}

.steps-img-box {
  width: 100%;
  display: flex;
  justify-content: flex-end;
  align-items: center;
}

.steps-image {
  width: 100%;
  max-width: 100%;
  height: auto;
  max-height: 1000px;
  object-fit: contain;
}

@media (max-width: 1399.98px) {
  .steps-image {
    max-height: 820px;
  }
}

@media (max-width: 1199.98px) {
  .steps-section {
    padding: 48px 0;
  }

  .steps6-content {
    max-width: 100%;
  }

  .steps-img-box {
    justify-content: center;
  }
}
</style>