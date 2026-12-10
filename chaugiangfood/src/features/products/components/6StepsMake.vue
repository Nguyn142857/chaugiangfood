<script setup lang="ts">
import Steps6 from '../../../assets/social image - square/Quy-trình-sản-xuất.png'

interface StepItem {
  number: number
  title: string
  description: string
}

const steps: StepItem[] = [
  {
    number: 1,
    title: 'Raw Material Inspection',
    description:
      'Ingredients and packaging are checked on arrival so only approved materials enter production.',
  },
  {
    number: 2,
    title: 'Formulation and Mixing',
    description:
      'Ingredients are blended precisely to the agreed recipe for consistent taste and quality.',
  },
  {
    number: 3,
    title: 'Filling',
    description:
      'The beverage is filled into cans or bottles on controlled filling lines.',
  },
  {
    number: 4,
    title: 'Sealing and Capping',
    description:
      'Each container is securely sealed to protect freshness and product integrity.',
  },
  {
    number: 5,
    title: 'Heat Treatment and Sterilization',
    description:
      'Heat treatment ensures food safety and a stable shelf life.',
  },
  {
    number: 6,
    title: 'Packing and Loading',
    description:
      'Products are packed into cartons, palletized and loaded, ready for domestic or export delivery.',
  },
]
</script>

<template>
  <section class="steps-section">
    <div class="steps-wrapper">
      <div class="row align-items-center g-4 g-xl-5">
        <!-- Cột trái: Tiêu đề + 6 bước -->
        <div class="col-12 col-xl-5">
          <div class="steps6-content">
            <h2 class="steps-title mb-0">
              How We Make It:<br />
              6 Steps to Quality Beverage
            </h2>

            <ol class="steps-list list-unstyled mb-0">
              <li v-for="step in steps" :key="step.number" class="step-item">
                <span class="step-num">{{ step.number }}.</span>
                <span class="step-body">
                  {{ step.title }}: {{ step.description }}
                </span>
              </li>
            </ol>
          </div>
        </div>

        <!-- Cột phải: Hình ảnh sơ đồ quy trình -->
        <div class="col-12 col-xl-7">
          <div class="steps-img-box">
            <img
              :src="Steps6"
              alt="How We Make It: 6 Steps to Quality Beverage"
              class="steps-image"
            />
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.steps-section {
  max-width: 1920px;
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
  min-height: 941px;
  display: flex;
  flex-direction: column;
  justify-content: flex-start;
  align-items: flex-start;
  gap: 2rem;
  text-align: left;
}

.steps-title {
  color: #05733b;
  font-family: var(--font-sans);
  font-size: clamp(2rem, 2.5vw, 2.5rem); /* 48px trên màn 1920px */
  font-weight: 700;
  line-height: 1.5; /* 72px tại 48px */
}

.steps-list {
  display: flex;
  flex-direction: column;
  gap: 1.75rem;
  width: 100%;
}

.step-item {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  color: #000000;
  font-family: var(--font-sans);
  font-size: clamp(1.1rem, 1.35vw, 1.4rem); /* ~26px vừa khít chiều cao 941px */
  line-height: 1.55;
}

.step-num {
  flex-shrink: 0;
  min-width: 24px;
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
  height: 1167px;
  object-fit: contain;
}

@media (max-width: 1399.98px) {
  .steps6-content {
    min-height: auto;
  }

  .steps-image {
    height: auto;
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