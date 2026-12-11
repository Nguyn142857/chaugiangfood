<script setup lang="ts">
import chainuoc from '../../../assets/social image - square/chainuoc.png'
import flashcon from '../../../assets/social image - square/flashcon.png'
import star from '../../../assets/social image - square/star.png'
import freedesign from '../../../assets/social image - square/freedesign.png'
import ContactBackground from '../../home/components/ContactBackground.vue'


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
    title: 'HIGHT QUALITY',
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
  }
]
</script>

<template>
  <main class="company-profile-page">
    <section class="profile-section">
      <div class="container py-5">
        <div class="profile-heading">
          <h1>Leadership Structure Of The Company</h1>
          <p>
            The Chau Giang Company's director, Mrs. Le Thi Tu, founded and grew the company over the
            years. Along with supporting Chau Giang Company continue expanding steadily nowadays, it
            is essential for the support and companionship of significant departments like the R&D team,
            Accounting Office, Human Resources, Import and Export Department, and Quality Control
            Department to regulate product quality and the production process. The company's long-term
            development objectives are ensured by the thorough selection and training of every component.
          </p>
        </div>
        <img :src="leadershipImage" alt="Chau Giang leadership structure" class="profile-image leadership-image" />
      </div>
    </section>

    <section class="profile-section profile-section-alt">
      <div class="container py-5">
        <div class="profile-grid">
          <img :src="directorImage" alt="Mrs. Le Thi Tu" class="profile-image" />
          <div>
            <h2>Founder and Director</h2>
            <p>
              Born in 1955, Ms. Le Thi Tu built her career in manufacturing. Drawing on the experience she gained over
              the years, she founded the Chau Giang factory in 1990, and it has been in continuous operation ever since.
            </p>
            <p>
              Under her leadership, Chau Giang has grown into an OEM and ODM beverage manufacturing partner with 4+
              factories, serving customers in 50+ countries and working with 100+ global brands.
            </p>
            <p>
              Her guiding goal is a life of "prosperity and happiness" (Ấm no - Hạnh phúc) for every employee and
              worker, which she regards as the foundation of the company's success today. She firmly believes that trust
              comes first in this business.
            </p>
            <p class="mb-0">
              <em>"Trust is built on reliability, transparency and responsibility to every partner."</em>
            </p>
          </div>
        </div>
      </div>
    </section>

    <section class="profile-section">
      <div class="container py-5">
        <div class="profile-grid profile-grid-reverse">
          <div>
            <h2>Employee System</h2>
            <p>At Chau Giang Food Processing Trade Co., Ltd., our workforce is the core foundation behind every
              high-quality beverage we produce. Backed by a large team of skilled Vietnamese technicians, factory
              operators, and dedicated specialists, every stage of production—from raw ingredient selection to automated
              packaging—is executed with precision. Through continuous training and strict adherence to international
              food safety standards, our employees ensure consistent excellence for both domestic and global partners.
            </p>
          </div>
          <img :src="employeeImage" alt="Chau Giang employee system" class="profile-image-employ" />
        </div>
      </div>
    </section>

    <section class="why-section py-5">
      <div class="container">
        <h2 class="section-title text-center mb-5">Why choose Us?</h2>
        <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-4">
          <div v-for="item in whyChooseItems" :key="item.title" class="col">
            <article class="why-card h-100 text-center p-4">
              <div class="why-icon-wrap mx-auto mb-3">
                <img :src="item.icon" :alt="item.alt" class="why-icon-img" />
              </div>
              <h3>{{ item.title }}</h3>
              <p>{{ item.subtitle }}</p>
            </article>
          </div>
        </div>
      </div>
    </section>
    <ContactBackground/>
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

.profile-section-alt {
  background: #f6faf6;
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
  border: 1px solid #dcead6;
  border-radius: 16px;
  background: #ffffff;
  transition: transform 0.22s ease, box-shadow 0.22s ease;
}

.why-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 14px 28px rgba(5, 115, 59, 0.12);
}

.why-icon-wrap {
  width: 96px;
  height: 96px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 14px;
  border-radius: 20px;
  background: #f3f9ee;
}

.why-icon-img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.why-card h3 {
  color: #05733b;
  font-size: 1rem;
  font-weight: 800;
  letter-spacing: 0.04em;
}

.why-card p {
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
