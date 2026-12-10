<script setup lang="ts">
import { computed, reactive, ref } from 'vue'
import ImgCol1Rows1 from '../../../assets/1.jpg'
import ImgCol2Rows1 from '../../../assets/2.jpg'
import ImgCol3Rows1 from '../../../assets/3.jpg'
import ImgCol4Rows1 from '../../../assets/4.jpg'
import ImgCol1Rows2 from '../../../assets/5.png'
import ImgCol2Rows2 from '../../../assets/6.jpg'
import ImgCol3Rows2 from '../../../assets/7.jpg'
import ImgCol4Rows2 from '../../../assets/9.jpg'
import bgImage from '../../../assets/social image - square/Artboard 1-100.jpg'
import CoTuimg from '../../../assets/social image - square/cô Tứ.jpg'
import SlideBanner from '../components/Slidesbanner.vue'



interface ProductItem {
  id: number
  name: string
  category: string
  badge?: string
  image: string
}

const categories = [
  'All Products',
  'Coconut Juice',
  'Sparkling Juice',
  'Fruit Juice',
  'Milk Drink',
  'Tea Drink',
  'Aloe Vera Drink',
  "Bird's Nest Drink",
  'Kombucha Drink',
  'Basil Seed Drink',
  'Coffee Drink',
  'Energy Drink'
] as const

type CategoryName = (typeof categories)[number]

interface ProductItem {
  id: number
  name: string
  category: Exclude<CategoryName, 'All Products'>
  badge?: string
  image: string
}

const selectedCategory = ref<CategoryName>('All Products')

const featuredProducts: ProductItem[] = [
  { id: 1, name: 'Pure Coconut Juice 330ml', category: 'Coconut Juice', badge: 'Best Seller', image: ImgCol1Rows1 },
  { id: 2, name: 'Mango Nectar Juice', category: 'Fruit Juice', badge: 'New', image: ImgCol2Rows1 },
  { id: 3, name: 'Aloe Vera Original Drink', category: 'Aloe Vera Drink', badge: 'Featured', image: ImgCol3Rows1 },
  { id: 4, name: 'Passion Fruit Sparkling', category: 'Sparkling Juice', image: ImgCol4Rows1 },
  { id: 5, name: 'Roasted Coconut Milk Drink', category: 'Milk Drink', badge: 'Special', image: ImgCol1Rows2 },
  { id: 6, name: 'Vietnamese Iced Milk Coffee', category: 'Coffee Drink', image: ImgCol2Rows2 },
  { id: 7, name: 'Pineapple Tropical Juice', category: 'Fruit Juice', image: ImgCol3Rows2 },
  { id: 8, name: 'Lychee Aloe Vera Drink', category: 'Aloe Vera Drink', badge: 'New', image: ImgCol4Rows2 },
  { id: 9, name: 'Lychee Aloe Vera Drink', category: "Bird's Nest Drink", badge: 'New', image: ImgCol4Rows2 },
  { id: 10, name: 'Lychee Aloe Vera Drink', category: 'Kombucha Drink', badge: 'New', image: ImgCol4Rows2 },
  { id: 11, name: 'Lychee Aloe Vera Drink', category: 'Basil Seed Drink', badge: 'New', image: ImgCol4Rows2 },
  { id: 12, name: 'Lychee Aloe Vera Drink', category: 'Energy Drink', badge: 'New', image: ImgCol4Rows2 }
]

const filteredProducts = computed(() => {
  if (selectedCategory.value === 'All Products') return featuredProducts
  return featuredProducts.filter((item) => item.category === selectedCategory.value)
})

const formData = reactive({
  name: '',
  surname: '',
  email: '',
  message: ''
})

const submitted = ref(false)
const errorMsg = ref('')

function handleSubmit() {
  errorMsg.value = ''
  if (!formData.name.trim() || !formData.email.trim() || !formData.message.trim()) {
    errorMsg.value = 'Please fill in Name, Email, and Message.'
    return
  }
  submitted.value = true
  formData.name = ''
  formData.surname = ''
  formData.email = ''
  formData.message = ''
}
</script>

<template>
  <main class="cg-home">
    <!-- 1. BANNER + CHỮ -->
    <SlideBanner />

    <!-- 4. SẢN PHẨM MỚI, ĐẶC BIỆT HOẶC NỔI BẬT -->
    <section id="featured-products" class="py-4">
  <div class="container">
    <div class="row row-cols-2 row-cols-lg-4 g-3 g-md-4">
      <div v-for="product in filteredProducts" :key="product.id" class="col">
        <div class="cg-product-card h-100 text-start">
          <div class="cg-product-thumb position-relative">
            <img
              :src="product.image"
              class="w-100 h-100 object-fit-cover"
              :alt="product.name"
            />
            <span v-if="product.badge" class="cg-product-badge">{{ product.badge }}</span>

            <!-- Lớp chữ hiện lên khi hover -->
            <div class="cg-product-overlay d-flex flex-column justify-content-end p-3">
              <span class="cg-overlay-cat text-uppercase">{{ product.category }}</span>
              <h3 class="cg-overlay-title mb-0">{{ product.name }}</h3>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>

    <div class="Ceo-About-us">
    <!-- 2. ABOUT + VIDEO -->
    <section class="Aboutus">
      <div class="container">
        <div class="about-frame">
          <div class="row align-items-stretch">
            <div class="col-12 col-lg-5">
              <div class="video-box">
                <iframe src="https://www.youtube.com/embed/lYsEiGUrlJY?rel=0" title="Chau Giang Food Company Profile"
                  allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                  allowfullscreen></iframe>
              </div>
            </div>

            <div class="col-12 col-lg-7">
              <div class="about-text-box">
                <span class="about-label">About Us</span>
                <h2 class="about-heading CGFprocessingtrade">
                  Chau Giang Food Processing Trade
                </h2>
                <p class="about-desc mb-0">
                  Established in 1990, Chau Giang Food Processing Trade Company, with more than 36
                  years of experience, is currently extending its cutting-edge production line system
                  and fostering its expansion into international markets, while continuously providing
                  the highest level of customer service to meet product quality and demand.
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- 8. CEO  -->
    <section class="CEO-Co-Tu">
      <div class="container">
        <div class="about-frame">
          <div class="row align-items-stretch">
            <div class="col-12 col-lg-8">
              <div class="about-text-box">
                <span class="about-label">Mrs. Le Thi Tu</span>
                <h2 class="about-heading CGFprocessingtrade">
                  <span class="ceo-role-italic">Founder and Director</span>
                </h2>
                <p class="about-desc mb-4">
                  Born in 1955, Ms. Le Thi Tu built her career in manufacturing. Drawing on the experience she gained
                  over the years, she founded the Chau Giang factory in 1990, and it has been in continuous operation
                  ever since.</p>
                <p class="about-desc mb-4">

                  Under her leadership, Chau Giang has grown into an OEM and ODM beverage manufacturing partner with 4+
                  factories, serving customers in 50+ countries and working with 100+ global brands.</p>
                <p class="about-desc mb-4">

                  Her guiding goal is a life of "prosperity and happiness" (Ấm no - Hạnh phúc) for every employee and
                  worker, which she regards as the foundation of the company's success today. She firmly believes that
                  trust comes first in this business.</p>
                <p class="ceo-quote mb-0">
                  "Trust is built on reliability, transparency and responsibility to every partner."
                </p>
              </div>
            </div>

            <div class="col-12 col-lg-4">
              <div class="video-box">
                <img :src="CoTuimg" alt="Co Tu Image" class="img-fluid w-100 h-100 object-fit-cover" />
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
</div>
    <!-- 7. FORM CONTACT -->
    <section id="contact-section" class="py-4 pb-5">
      <div class="container">
        <div class="BGfrom d-flex justify-content-center align-items-start px-3 px-md-4 py-5"
          :style="{ backgroundImage: `url(${bgImage})` }">
          <form class="SubFrom text-start" @submit.prevent="handleSubmit">
            <div v-if="errorMsg" class="alert alert-danger py-2 px-3 small mb-3" role="alert">
              {{ errorMsg }}
            </div>

            <div v-if="submitted" class="alert alert-success py-2 px-3 small mb-3" role="status">
              Thank you! Your message has been sent.
            </div>

            <div class="row g-3 mb-3">
              <div class="col-12 col-md-6">
                <label for="Name" class="form-label cg-label">Name</label>
                <input id="Name" v-model="formData.name" type="text" placeholder="Enter your name"
                  class="form-control cg-input" />
              </div>

              <div class="col-12 col-md-6">
                <label for="Surname" class="form-label cg-label">Surname</label>
                <input id="Surname" v-model="formData.surname" type="text" placeholder="Enter your surname"
                  class="form-control cg-input" />
              </div>
            </div>

            <div class="mb-3">
              <label for="Email" class="form-label cg-label">Email</label>
              <input id="Email" v-model="formData.email" type="email" placeholder="name@company.com"
                class="form-control cg-input" />
            </div>

            <div class="mb-4">
              <label for="Message" class="form-label cg-label">Message</label>
              <textarea id="Message" v-model="formData.message" rows="4" placeholder="Write your message here..."
                class="form-control cg-input"></textarea>
            </div>

            <button type="submit" class="btn cg-submit-btn w-100 py-2 fw-semibold" style="background-color: #05733B; color: white;">
              Submit
            </button>
          </form>
        </div>
      </div>
    </section>
  </main>
</template>

<style scoped>
.CEO-Co-Tu .about-label {
  /* Ví dụ: đổi cỡ chữ hoặc màu cho dòng "Mrs. Le Thi Tu" */
  font-size: 4rem;
  font-weight: 700;
  color: #000;
}

.CEO-Co-Tu .about-heading i {
  color: #000;
  /* Giữ đúng màu xanh của CGFprocessingtrade nếu cần */
  font-weight: 400;
  font-size: 2rem;
  font: italic;
}

.CEO-Co-Tu .ceo-role-italic {
  color: #000000;
  font-weight: 400;
  font-size: 2rem;
  font-style: italic;
}

.CEO-Co-Tu .about-desc{
  font-size: 1.4rem;
}

.CEO-Co-Tu .ceo-quote {
  color: #05733B;
  font-size: 1.2rem;
  line-height: 1.65;
  font: italic bold;
  margin-top: 0.75rem;
}

.about-frame {
  padding: 12px;
}

.video-box {
  position: relative;
  width: 100%;
  height: 100%;
  min-height: 360px;
  overflow: hidden;
}

.video-box iframe {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  border: 0;
}

.about-text-box {
  background-color: #d9edc2;
  height: 100%;
  min-height: 440px;
  padding: 84px 72px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-start;
  text-align: left;
  white-space: pre-line;
}

.about-label {
  color: #1f2937;
  font-size: 3rem;
  font-weight: 500;
  margin-bottom: 8px;
}

.about-heading {
  color: #1b7a3d;
  font-size: clamp(1.5rem, 2.1vw, 2rem);
  font-weight: 600;
  line-height: 1.3;
  margin-bottom: 16px;
}

.about-desc {
  color: #1f2937;
  font-size: 0.98rem;
  line-height: 1.65;
}

.CEO-Co-Tu .about-desc {
  color: #1f2937;
  font-size: 1.2rem;
  line-height: 1.65;
}

@media (max-width: 991.98px) {
  .video-box {
    min-height: 280px;
    aspect-ratio: 16 / 9;
  }

  .about-text-box {
    min-height: auto;
    padding: 32px 24px;
  }
}

.cg-home {
  width: 100%;
  max-width: 1920px;
  margin: 0 auto;
  background-color: #fbfcf8;
  color: #1e3928;
}

.cg-home :deep(.container) {
  max-width: 1920px;
}

.BGfrom {
  width: 100vw;
  max-width: 1920px;
  margin-left: calc(var(--bs-gutter-x, 1.5rem) / -2);
  height: 100%;
  min-height: 980px;
  background-position: center top;
  background-repeat: no-repeat;
  background-size: cover;
}

/* 1. Banner + Chữ */
.cg-hero {
  overflow: hidden;
}

.cg-hero-img {
  min-height: 420px;
  max-height: 620px;
  object-fit: cover;
}

.cg-hero-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(90deg, rgba(12, 46, 26, 0.78) 0%, rgba(12, 46, 26, 0.35) 60%, rgba(12, 46, 26, 0.1) 100%);
}

.cg-hero-badge {
  display: inline-block;
  background: rgba(140, 197, 64, 0.25);
  border: 1px solid #8CC540;
  color: #d9f3b4;
  font-size: 0.78rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  padding: 5px 12px;
  border-radius: 999px;
}

.TVIES {
  font-size: clamp(2rem, 4.5vw, 3.2rem);
  color: #8CC540;
  font-weight: 300;
  letter-spacing: 0.5px;
}

.cg-hero-sub {
  max-width: 540px;
  font-size: 1rem;
  color: rgba(255, 255, 255, 0.9);
}

.cg-btn-lime {
  background-color: #8CC540;
  border: none;
  color: #163322;
}

.cg-btn-lime:hover {
  background-color: #9ed455;
  color: #163322;
}

/* 2. About + Video */
.bg-tropical {
  background-color: #8CC540 !important;
}

.CGFprocessingtrade {
  font-size: 1.75rem;
  color: #05733B;
  font-weight: 700;
  letter-spacing: 0.3px;
}

.cg-product-card {
  background: #ffffff;
  overflow: hidden;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.cg-product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 10px 22px rgba(5, 115, 59, 0.14);
}

.cg-product-thumb {
  aspect-ratio: 1 / 1;
  background: #f3f7f2;
  overflow: hidden;
}

.cg-product-thumb img {
  transition: transform 0.45s ease;
}

.cg-product-card:hover .cg-product-thumb img {
  transform: scale(1.06);
}

.cg-product-badge {
  position: absolute;
  top: 10px;
  left: 10px;
  z-index: 2;
  background: #8CC540;
  color: #193322;
  font-size: 0.72rem;
  font-weight: 700;
  padding: 4px 10px;
}

/* Lớp phủ chữ trượt từ dưới lên */
.cg-product-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    to top,
    rgba(0, 0, 0, 0.92) 0%,
    rgba(5, 115, 59, 0) 100%
  );
  opacity: 0;
  transform: translateY(16px);
  transition: opacity 0.3s ease, transform 0.3s ease;
}

.cg-product-card:hover .cg-product-overlay {
  opacity: 1;
  transform: translateY(0);
}

.cg-overlay-cat {
  color: #d9f3b4;
  font-size: 0.72rem;
  font-weight: 700;
  letter-spacing: 0.08em;
  margin-bottom: 4px;
}

.cg-overlay-title {
  color: #ffffff;
  font-size: 1rem;
  font-weight: 700;
  line-height: 1.35;
}
</style>