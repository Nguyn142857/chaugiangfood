<script setup lang="ts">
import chainuoc from '../../../assets/social image - square/chainuoc.png'
import flashcon from '../../../assets/social image - square/flashcon.png'
import star from '../../../assets/social image - square/star.png'
import freedesign from '../../../assets/social image - square/freedesign.png'
import ContactBackground from '../../home/components/ContactBackground.vue'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()

const leadershipImage = '/public/images/introduce/introduce_leadership_group.png'
const directorImage = '/public/images/introduce/MrsTu.jpg'
const employeeImage = '/public/images/news/news6.jpg'

interface WhyChooseItem {
  title: string
  subtitle: string
  icon: string
  alt: string
}

const whyChooseItems: WhyChooseItem[] = [
  {
    title: 'HIGH QUALITY',
    subtitle:
      'Product quality is always developed by CG Food to meet national and international requirements. We are certain that our products will have a natural flavor, be highly nutritious, and follow the latest trends in the market.',
    icon: star,
    alt: 'High Quality'
  },
  {
    title: 'FAST DELIVERY',
    subtitle:
      'In order to ensure the leading time in accordance with client requests, CG Food has a sizable packing and labeling area. We also have a skilled logistic crew on hand to assist you whenever you need it.',
    icon: flashcon,
    alt: 'Fast Delivery'
  },
  {
    title: 'FLEXIBLE PACKAGING',
    subtitle:
      'We consistently satisfy the demands for product packaging from clients across the global market by combining modernism and experience. Our employees are trained to catch up with recent trends of packing specification.',
    icon: freedesign,
    alt: 'Flexible Packaging'
  },
  {
    title: 'FREE SAMPLE',
    subtitle:
      'Because their satisfaction makes us happy, we only deliver the best products to our consumers. In order for the model to rapidly reach clients, we always select the best shipping services.',
    icon: chainuoc,
    alt: 'Free Sample'
  },
  {
    title: 'OEM / ODM',
    subtitle:
      'Comprehensive OEM & ODM beverage manufacturing solutions tailored to your brand specifications.',
    icon: freedesign, // Bạn thay icon riêng cho OEM nếu có nhé
    alt: 'OEM / ODM'
  }
]
</script>

<template>
  <main class="company-profile-page">
    <section class="profile-section">
      <div class="container py-5">
        <div class="profile-heading">
          <h1>{{ t('about.leadership') }}</h1>
          <p>
            {{ t('about.leadershipIntro') }}
          </p>
        </div>
        <img loading="lazy" decoding="async" :src="leadershipImage" alt="Chau Giang leadership structure" class="profile-image leadership-image" />
      </div>
    </section>

    <section class="profile-section profile-section-alt">
      <div class="container py-5">
        <div class="profile-grid">
          <img loading="lazy" decoding="async" :src="directorImage" alt="Mrs. Le Thi Tu" class="profile-image" />
          <div>
            <h2>{{ t('about.founder') }}</h2>
            <p>{{ t('about.founderP1') }}</p>
            <!-- <p>{{ t('about.founderP2') }}</p> -->
            <p>{{ t('about.founderP3') }}</p>
            <p class="mb-0">
              <em>"{{ t('about.founderQuote') }}"</em>
            </p>
          </div>
        </div>
      </div>
    </section>

    <section class="profile-section">
      <div class="container py-5">
        <div class="profile-grid profile-grid-reverse">
          <div>
            <h2>{{ t('about.employee') }}</h2>
            <p>{{ t('about.employeeIntro') }}</p>
          </div>
          <img loading="lazy" decoding="async" :src="employeeImage" alt="Chau Giang employee system" class="profile-image-employ" />
        </div>
      </div>
    </section>

    <!-- Why choose us -->
    <section class="content-section py-5">
      <div class="container py-2 py-lg-4">
        <div class="text-center mb-5">
          <h2 class="section-title mb-2">{{ t('about.why') }}</h2>
        </div>

        <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-5 g-4">
          <div v-for="item in whyChooseItems" :key="item.title" class="col">
            <div class="why-card h-100 text-center p-4">
              <div class="why-icon-wrap mx-auto mb-3">
                <img loading="lazy" decoding="async" :src="item.icon" :alt="item.alt" class="why-icon-img" />
              </div>
              <h3 class="why-card-title mb-2">
                {{ item.title === 'HIGH QUALITY' ? t('about.quality')
                  : item.title === 'FAST DELIVERY' ? t('about.delivery')
                  : item.title === 'FLEXIBLE PACKAGING' ? t('about.packaging')
                  : item.title === 'FREE SAMPLE' ? t('about.sample')
                  : t('about.oem') }}
              </h3>
              <!-- <p class="why-card-desc">{{ item.subtitle }}</p> -->
            </div>
          </div>
        </div>
      </div>
    </section>

    <ContactBackground />
  </main>
</template>

<style scoped>
.company-profile-page {
  color: #19332a;
  background: #ffffff;
}

.profile-section {
  background: #ffffff;
}

.profile-heading {
  max-width: 1120px;
  margin: 0 auto 2.5rem;
  text-align: center;
}

.profile-heading h1,
.profile-grid h2,
.section-title {
  color: #05733b;
  font-weight: 800;
}

.profile-heading h1 {
  font-size: clamp(1.8rem, 3vw, 2.5rem);
  margin-bottom: 1.25rem;
}

.profile-heading p,
.profile-grid p {
  color: #42584c;
  font-size: clamp(1rem, 1.35vw, 1.15rem);
  line-height: 1.8;
  margin-bottom: 0;
}

.profile-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: center;
  gap: clamp(2rem, 5vw, 5rem);
}

.profile-grid h2 {
  font-size: clamp(1.6rem, 2.8vw, 2.25rem);
  margin-bottom: 1.25rem;
}

.profile-image {
  width: 100%;
  max-height: 620px;
  border-radius: 16px;
  object-fit: cover;
  box-shadow: 0 12px 30px rgba(5, 115, 59, 0.12);
}

.profile-image-employ {
  width: 100%;
  aspect-ratio: 4 / 3;
  height: auto;
  display: block;
  border-radius: 16px;
  object-fit: cover;
  object-position: center;
  box-shadow: 0 12px 30px rgba(5, 115, 59, 0.12);
}

.leadership-image {
  max-height: none;
  object-fit: contain;
  box-shadow: none;
}

.section-title {
  font-size: clamp(1.6rem, 2.8vw, 2.25rem);
}

.why-card {
  border-radius: 16px;
}

.why-card:hover {
  transform: translateY(-5px);
}

.why-icon-wrap {
  width: 300px;
  height: 300px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 14px;
  border-radius: 20px;
}

.why-icon-img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.why-card h3,
.why-card-title {
  color: #05733b;
  font-size: 1rem;
  font-weight: 800;
  letter-spacing: 0.04em;
}

.why-card p,
.why-card-desc {
  color: #5a6c61;
  font-size: 0.9rem;
  line-height: 1.6;
  margin-bottom: 0;
}

@media (max-width: 767.98px) {
  .profile-grid {
    grid-template-columns: 1fr;
  }

  .profile-grid-reverse .profile-image {
    order: 2;
  }
}
</style>