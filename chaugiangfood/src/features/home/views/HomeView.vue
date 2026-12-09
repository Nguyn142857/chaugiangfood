<script setup lang="ts">
import { computed, reactive, ref } from 'vue'
import banner1 from '../../../assets/bac1a5d616ade4ce79ed07ee6bd32870c5c5da16.jpg'
import ImgCol1Rows1 from '../../../assets/1.jpg'
import ImgCol2Rows1 from '../../../assets/2.jpg'
import ImgCol3Rows1 from '../../../assets/3.jpg'
import ImgCol4Rows1 from '../../../assets/4.jpg'
import ImgCol1Rows2 from '../../../assets/5.png'
import ImgCol2Rows2 from '../../../assets/6.jpg'
import ImgCol3Rows2 from '../../../assets/7.jpg'
import ImgCol4Rows2 from '../../../assets/9.jpg'
import bgImage from '../../../assets/social image - square/Artboard 1-100.jpg'

interface ProductItem {
  id: number
  name: string
  category: string
  badge?: string
  image: string
}

const categories = ['All Products', 'Coconut Water', 'Fruit Juice', 'Aloe Vera', 'Coffee & Tea', 'Energy Drink']
const selectedCategory = ref('All Products')

const featuredProducts: ProductItem[] = [
  { id: 1, name: 'Pure Coconut Water 330ml', category: 'Coconut Water', badge: 'Best Seller', image: ImgCol1Rows1 },
  { id: 2, name: 'Mango Nectar Juice', category: 'Fruit Juice', badge: 'New', image: ImgCol2Rows1 },
  { id: 3, name: 'Aloe Vera Original Drink', category: 'Aloe Vera', badge: 'Featured', image: ImgCol3Rows1 },
  { id: 4, name: 'Passion Fruit Sparkling', category: 'Fruit Juice', image: ImgCol4Rows1 },
  { id: 5, name: 'Roasted Coconut Milk', category: 'Coconut Water', badge: 'Special', image: ImgCol1Rows2 },
  { id: 6, name: 'Vietnamese Iced Milk Coffee', category: 'Coffee & Tea', image: ImgCol2Rows2 },
  { id: 7, name: 'Pineapple Tropical Juice', category: 'Fruit Juice', image: ImgCol3Rows2 },
  { id: 8, name: 'Lychee Aloe Vera', category: 'Aloe Vera', badge: 'New', image: ImgCol4Rows2 }
]

const filteredProducts = computed(() => {
  if (selectedCategory.value === 'All Products') return featuredProducts
  return featuredProducts.filter((item) => item.category === selectedCategory.value)
})

const mainNews = {
  title: 'Chau Giang Food Expands OEM/ODM Beverage Production Lines for Global Export',
  date: 'December 2026',
  category: 'Company News',
  summary:
    'Upgrading automated filling and sterilization technology at Tan Phu Trung Industrial Park to meet international standards across 100+ markets.',
  image: ImgCol1Rows2
}

const sideNews = [
  {
    id: 1,
    title: 'Showcasing Tropical Beverage Innovations at International Food Expo',
    date: 'November 2026',
    category: 'Event',
    image: ImgCol2Rows1
  },
  {
    id: 2,
    title: 'Sustainable Sourcing from Mekong Delta Coconut & Fruit Farms',
    date: 'October 2026',
    category: 'Sustainability',
    image: ImgCol3Rows1
  }
]

const whyChooseItems = [
  {
    icon: 'bi-award-fill',
    title: '35+ Years of Experience',
    desc: 'Established in 1990 with deep expertise in tropical beverage formulation and manufacturing.'
  },
  {
    icon: 'bi-shield-check',
    title: 'International Certifications',
    desc: 'Compliant with HACCP, ISO, HALAL, FDA, and global retail audit standards.'
  },
  {
    icon: 'bi-gear-wide-connected',
    title: 'Full OEM / ODM Service',
    desc: 'Custom R&D recipes, flexible packaging (can, PET, glass), and private label design.'
  },
  {
    icon: 'bi-globe-americas',
    title: 'Global Export Network',
    desc: 'Trusted beverage partner supplying partners across more than 100 countries.'
  }
]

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
    <section class="cg-hero position-relative">
      <img :src="banner1" class="w-100 d-block cg-hero-img" alt="Chau Giang Food Banner" />
      <div class="cg-hero-overlay d-flex align-items-center">
        <div class="container text-start text-white">
          <span class="cg-hero-badge text-uppercase">Chau Giang Food Processing Trade</span>
          <h1 class="TVIES mt-2 mb-3">Tropical Vibes in Every Sip</h1>
          <p class="cg-hero-sub mb-4">
            Leading OEM / ODM tropical fruit juice &amp; coconut beverage manufacturer in Vietnam since 1990.
          </p>
          <div class="d-flex flex-wrap gap-2">
            <a href="#featured-products" class="btn cg-btn-lime fw-semibold px-4 py-2">Explore Products</a>
            <a href="#contact-section" class="btn btn-outline-light fw-semibold px-4 py-2">OEM / ODM Inquiry</a>
          </div>
        </div>
      </div>
    </section>

    <!-- 2. ABOUT + VIDEO -->
    <section class="py-5">
      <div class="container">
        <div class="bg-tropical rounded-4 p-3 p-md-4 p-lg-5 shadow-sm">
          <div class="row g-4 align-items-center">
            <div class="col-12 col-lg-6">
              <div class="ratio ratio-16x9 rounded-3 overflow-hidden shadow">
                <iframe
                  src="https://www.youtube.com/embed/lYsEiGUrlJY?rel=0"
                  title="Chau Giang Food Company Profile"
                  allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                  allowfullscreen
                ></iframe>
              </div>
            </div>
            <div class="col-12 col-lg-6 text-start">
              <span class="text-uppercase fw-semibold d-block mb-1 text-white" style="letter-spacing: 1.5px;">
                About Us
              </span>
              <h2 class="mb-3 CGFprocessingtrade">
                Chau Giang Food Processing Trade Co., Ltd.
              </h2>
              <p class="fw-light lh-lg mb-3 text-white">
                Established in 1990, Chau Giang Food Processing Trade Company, with more than 35 years
                of experience, is currently extending its cutting-edge production line system and
                fostering its expansion into international markets, while continuously providing the
                highest level of customer service to meet product quality and demand.
              </p>
              <a href="/about" class="btn btn-light text-success fw-semibold px-4 py-2 rounded-pill">
                Learn More
              </a>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- 3. CATEGORY SẢN PHẨM -->
    <section class="pb-3">
      <div class="container">
        <div class="cg-category-bar d-flex align-items-center justify-content-start justify-content-lg-center gap-2">
          <button
            v-for="cat in categories"
            :key="cat"
            type="button"
            class="cg-cat-pill"
            :class="{ 'is-active': selectedCategory === cat }"
            @click="selectedCategory = cat"
          >
            {{ cat }}
          </button>
        </div>
      </div>
    </section>

    <!-- 4. SẢN PHẨM MỚI, ĐẶC BIỆT HOẶC NỔI BẬT -->
    <section id="featured-products" class="py-4">
      <div class="container">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-end mb-4 text-start">
          <div>
            <span class="cg-section-kicker">OUR BEVERAGES</span>
            <h2 class="cg-section-title mb-0">New &amp; Featured Products</h2>
          </div>
          <a href="/products" class="cg-view-all mt-2 mt-md-0">View All Products →</a>
        </div>

        <div class="row row-cols-2 row-cols-lg-4 g-3 g-md-4">
          <div v-for="product in filteredProducts" :key="product.id" class="col">
            <div class="cg-product-card h-100 text-start">
              <div class="cg-product-thumb position-relative">
                <img :src="product.image" class="w-100 h-100 object-fit-cover" :alt="product.name" />
                <span v-if="product.badge" class="cg-product-badge">{{ product.badge }}</span>
              </div>
              <div class="p-3">
                <small class="text-muted d-block mb-1">{{ product.category }}</small>
                <h3 class="cg-product-name mb-0">{{ product.name }}</h3>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- 5. BLOG AND NEWS (Thanh tiêu đề + 1 khối lớn bên trái, 2 khối nhỏ bên phải) -->
    <section class="py-5">
      <div class="container">
        <!-- Thanh tiêu đề Blog and News -->
        <div class="cg-blog-header-bar d-flex justify-content-between align-items-center px-4 py-3 mb-4 rounded-3">
          <h2 class="cg-section-title mb-0">Blog &amp; News</h2>
          <a href="/blog" class="cg-view-all">More Stories →</a>
        </div>

        <!-- Lưới bất đối xứng đúng sơ đồ: 1 cột lớn trái + 2 khối xếp chồng bên phải -->
        <div class="row g-4 align-items-stretch">
          <!-- Khối lớn bên trái -->
          <div class="col-12 col-lg-6">
            <article class="cg-news-main-card h-100 d-flex flex-column text-start">
              <div class="cg-news-main-img">
                <img :src="mainNews.image" class="w-100 h-100 object-fit-cover" :alt="mainNews.title" />
              </div>
              <div class="p-4 d-flex flex-column flex-grow-1">
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="cg-news-tag">{{ mainNews.category }}</span>
                  <small class="text-muted">{{ mainNews.date }}</small>
                </div>
                <h3 class="cg-news-main-title mb-2">{{ mainNews.title }}</h3>
                <p class="text-muted small mb-0">{{ mainNews.summary }}</p>
              </div>
            </article>
          </div>

          <!-- 2 khối xếp chồng bên phải -->
          <div class="col-12 col-lg-6 d-flex flex-column gap-4">
            <article
              v-for="item in sideNews"
              :key="item.id"
              class="cg-news-side-card flex-grow-1 d-flex flex-column flex-sm-row overflow-hidden text-start"
            >
              <div class="cg-news-side-img flex-shrink-0">
                <img :src="item.image" class="w-100 h-100 object-fit-cover" :alt="item.title" />
              </div>
              <div class="p-3 p-md-4 d-flex flex-column justify-content-center">
                <div class="d-flex align-items-center gap-2 mb-2">
                  <span class="cg-news-tag">{{ item.category }}</span>
                  <small class="text-muted">{{ item.date }}</small>
                </div>
                <h3 class="cg-news-side-title mb-0">{{ item.title }}</h3>
              </div>
            </article>
          </div>
        </div>
      </div>
    </section>

    <!-- 6. WHY CHOOSE US + TITLE + DẢI THỐNG KÊ -->
    <section class="py-5 cg-why-section">
      <div class="container">
        <div class="text-center mb-4">
          <span class="cg-section-kicker">OUR STRENGTHS</span>
          <h2 class="cg-section-title mb-2">Why Choose Us</h2>
          <p class="text-muted mx-auto mb-0" style="max-width: 620px;">
            Partnering with global distributors and retail brands to deliver safe, flavorful, and market-ready beverages.
          </p>
        </div>

        <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-4 mb-4">
          <div v-for="item in whyChooseItems" :key="item.title" class="col">
            <div class="cg-why-card h-100 p-4 text-start">
              <div class="cg-why-icon mb-3">
                <i :class="['bi', item.icon]"></i>
              </div>
              <h3 class="cg-why-title mb-2">{{ item.title }}</h3>
              <p class="text-muted small mb-0">{{ item.desc }}</p>
            </div>
          </div>
        </div>

        <!-- Thanh ngang bên dưới Why Choose Us đúng theo khung layout -->
        <div class="cg-stats-strip rounded-3 px-4 py-3">
          <div class="row text-center g-3">
            <div class="col-4">
              <strong class="cg-stat-num d-block">1990</strong>
              <span class="cg-stat-label">Established</span>
            </div>
            <div class="col-4 border-start border-end border-success-subtle">
              <strong class="cg-stat-num d-block">04+</strong>
              <span class="cg-stat-label">Modern Factories</span>
            </div>
            <div class="col-4">
              <strong class="cg-stat-num d-block">100+</strong>
              <span class="cg-stat-label">Export Nations</span>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- 7. FORM CONTACT -->
    <section id="contact-section" class="py-4 pb-5">
      <div class="container">
        <div class="BGfrom rounded-4 px-3 px-md-4 py-5" :style="{ backgroundImage: `url(${bgImage})` }">
          <form class="SubFrom text-start" @submit.prevent="handleSubmit">
            <h3 class="cg-form-title mb-1">Contact Us</h3>
            <p class="cg-form-subtitle mb-4">
              Send us your inquiry about OEM/ODM beverages, product catalog, or export partnership.
            </p>

            <div v-if="errorMsg" class="alert alert-danger py-2 px-3 small mb-3" role="alert">
              {{ errorMsg }}
            </div>

            <div v-if="submitted" class="alert alert-success py-2 px-3 small mb-3" role="status">
              Thank you! Your message has been sent.
            </div>

            <div class="row g-3 mb-3">
              <div class="col-12 col-md-6">
                <label for="Name" class="form-label cg-label">Name</label>
                <input
                  id="Name"
                  v-model="formData.name"
                  type="text"
                  placeholder="Enter your name"
                  class="form-control cg-input"
                />
              </div>

              <div class="col-12 col-md-6">
                <label for="Surname" class="form-label cg-label">Surname</label>
                <input
                  id="Surname"
                  v-model="formData.surname"
                  type="text"
                  placeholder="Enter your surname"
                  class="form-control cg-input"
                />
              </div>
            </div>

            <div class="mb-3">
              <label for="Email" class="form-label cg-label">Email</label>
              <input
                id="Email"
                v-model="formData.email"
                type="email"
                placeholder="name@company.com"
                class="form-control cg-input"
              />
            </div>

            <div class="mb-4">
              <label for="Message" class="form-label cg-label">Message</label>
              <textarea
                id="Message"
                v-model="formData.message"
                rows="4"
                placeholder="Write your message here..."
                class="form-control cg-input"
              ></textarea>
            </div>

            <button type="submit" class="btn cg-submit-btn w-100 py-2 fw-semibold">
              Submit
            </button>
          </form>
        </div>
      </div>
    </section>
  </main>
</template>

<style scoped>
.cg-home {
  background-color: #fbfcf8;
  color: #1e3928;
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

/* 3. Category Bar */
.cg-category-bar {
  overflow-x: auto;
  padding: 12px 16px;
  background: #ffffff;
  border: 1px solid #dcead6;
  border-radius: 12px;
}

.cg-cat-pill {
  border: 1px solid #d5e6cf;
  background: #f6faf4;
  color: #1e3928;
  font-size: 0.88rem;
  font-weight: 600;
  padding: 7px 16px;
  border-radius: 999px;
  white-space: nowrap;
  cursor: pointer;
  transition: all 0.2s ease;
}

.cg-cat-pill:hover,
.cg-cat-pill.is-active {
  background: #05733B;
  border-color: #05733B;
  color: #ffffff;
}

/* 4. Products */
.cg-section-kicker {
  display: block;
  color: #6e9a38;
  font-size: 0.75rem;
  font-weight: 800;
  letter-spacing: 0.14em;
}

.cg-section-title {
  color: #05733B;
  font-size: 1.65rem;
  font-weight: 700;
}

.cg-view-all {
  color: #05733B;
  font-size: 0.9rem;
  font-weight: 700;
  text-decoration: none;
}

.cg-view-all:hover {
  text-decoration: underline;
}

.cg-product-card {
  background: #ffffff;
  border: 1px solid #e1ede0;
  border-radius: 14px;
  overflow: hidden;
  transition: transform 0.22s ease, box-shadow 0.22s ease;
}

.cg-product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 10px 22px rgba(5, 115, 59, 0.1);
}

.cg-product-thumb {
  aspect-ratio: 1 / 1;
  background: #f3f7f2;
  overflow: hidden;
}

.cg-product-badge {
  position: absolute;
  top: 10px;
  left: 10px;
  background: #8CC540;
  color: #193322;
  font-size: 0.72rem;
  font-weight: 700;
  padding: 4px 10px;
  border-radius: 999px;
}

.cg-product-name {
  font-size: 1rem;
  font-weight: 700;
  color: #1e3928;
}

/* 5. Blog & News (1 trái + 2 phải) */
.cg-blog-header-bar {
  background: #ffffff;
  border: 1px solid #dcead6;
}

.cg-news-main-card,
.cg-news-side-card {
  background: #ffffff;
  border: 1px solid #dcead6;
  border-radius: 14px;
  overflow: hidden;
}

.cg-news-main-img {
  height: 270px;
}

.cg-news-side-img {
  width: 200px;
  min-height: 165px;
}

.cg-news-tag {
  background: rgba(140, 197, 64, 0.2);
  color: #05733B;
  font-size: 0.72rem;
  font-weight: 700;
  padding: 3px 10px;
  border-radius: 999px;
}

.cg-news-main-title {
  font-size: 1.25rem;
  font-weight: 700;
  color: #1e3928;
}

.cg-news-side-title {
  font-size: 1.02rem;
  font-weight: 700;
  color: #1e3928;
  line-height: 1.45;
}

/* 6. Why Choose Us */
.cg-why-section {
  background: #f3f9ee;
  border-top: 1px solid #dcead6;
  border-bottom: 1px solid #dcead6;
}

.cg-why-card {
  background: #ffffff;
  border: 1px solid #dcead6;
  border-radius: 14px;
}

.cg-why-icon {
  width: 44px;
  height: 44px;
  border-radius: 10px;
  background: linear-gradient(135deg, #05733B 0%, #8CC540 100%);
  color: #ffffff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.2rem;
}

.cg-why-title {
  font-size: 1.05rem;
  font-weight: 700;
  color: #05733B;
}

.cg-stats-strip {
  background: #ffffff;
  border: 1px solid #cfe3c7;
}

.cg-stat-num {
  color: #05733B;
  font-size: 1.5rem;
  font-weight: 800;
}

.cg-stat-label {
  color: #4f6357;
  font-size: 0.85rem;
  font-weight: 600;
}

/* 7. Form Contact */
.BGfrom {
  width: 100%;
  min-height: 540px;
  display: flex;
  justify-content: center;
  align-items: center;
  background-size: cover;
  background-position: center;
  background-repeat: no-repeat;
}

.SubFrom {
  width: 100%;
  max-width: 720px;
  padding: 28px 24px;
  border-radius: 16px;
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(8px);
  border: 1px solid #d5e6cf;
  box-shadow: 0 12px 28px rgba(5, 115, 59, 0.12);
}

.cg-form-title {
  color: #05733B;
  font-size: 1.5rem;
  font-weight: 700;
}

.cg-form-subtitle {
  color: #4f6357;
  font-size: 0.92rem;
}

.cg-label {
  color: #1e3928;
  font-size: 0.88rem;
  font-weight: 600;
  margin-bottom: 6px;
}

.cg-input {
  background-color: #ffffff;
  border: 1px solid #cde0c5;
  border-radius: 8px;
  padding: 9px 12px;
  font-size: 0.92rem;
}

.cg-input:focus {
  border-color: #05733B;
  box-shadow: 0 0 0 0.2rem rgba(5, 115, 59, 0.15);
}

.cg-submit-btn {
  background-color: #05733B;
  border: none;
  border-radius: 8px;
  color: #ffffff;
  transition: background-color 0.2s ease;
}

.cg-submit-btn:hover {
  background-color: #045c2f;
  color: #ffffff;
}

@media (max-width: 576px) {
  .cg-news-side-img {
    width: 100%;
    height: 180px;
  }
}
</style>