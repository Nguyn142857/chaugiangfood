<script setup lang="ts">
import DOMPurify from 'dompurify'
import { onMounted, ref } from 'vue'
import newsFallbackImage from '../../../assets/social image - square/Bentre template_batcheditor_fotor (1).jpg'

type NewsType = 'NEWS' | 'EVENT'

interface NewsArticle {
  id: number
  title: string
  slug: string
  summary?: string
  imageUrl?: string
  eventType: NewsType
  featured: boolean
  publishedAt?: string
}

interface PageResponse<T> {
  content: T[]
  totalPages: number
}

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const articles = ref<NewsArticle[]>([])
const activeType = ref<NewsType>('NEWS')
const page = ref(0)
const totalPages = ref(0)
const loading = ref(false)
const errorMessage = ref('')

async function loadArticles() {
  loading.value = true
  errorMessage.value = ''

  try {
    const params = new URLSearchParams({
      type: activeType.value,
      page: String(page.value),
      size: '9'
    })
    const response = await fetch(`${apiBaseUrl}/api/news?${params}`)
    if (!response.ok) throw new Error('Unable to load news articles.')
    const result = await response.json() as PageResponse<NewsArticle>
    articles.value = result.content
    totalPages.value = result.totalPages
  } catch {
    articles.value = []
    totalPages.value = 0
    errorMessage.value = 'Không thể tải bài viết lúc này. Vui lòng thử lại sau.'
  } finally {
    loading.value = false
  }
}

function changeType(type: NewsType) {
  if (activeType.value === type) return
  activeType.value = type
  page.value = 0
  void loadArticles()
}

function changePage(nextPage: number) {
  if (nextPage < 0 || nextPage >= totalPages.value) return
  page.value = nextPage
  void loadArticles()
  window.scrollTo({ top: 0, behavior: 'smooth' })
}

function imageUrl(path?: string) {
  if (!path) return newsFallbackImage
  if (/^(https?:)?\/\//i.test(path) || path.startsWith('data:')) return path
  return `${apiBaseUrl}${path.startsWith('/') ? '' : '/'}${path}`
}

function formatDate(value?: string) {
  if (!value) return 'Châu Giang Food'
  const date = new Date(value)
  return Number.isNaN(date.getTime())
    ? 'Châu Giang Food'
    : new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: 'long', year: 'numeric' }).format(date)
}

function summaryText(value?: string) {
  return value
    ? DOMPurify.sanitize(value, { ALLOWED_TAGS: [], ALLOWED_ATTR: [] })
    : 'Cùng khám phá thêm những tin tức mới nhất từ Châu Giang Food.'
}

onMounted(loadArticles)
</script>

<template>
  <main class="news-page">
    <section class="news-hero">
      <div class="news-hero-orb news-hero-orb-one"></div>
      <div class="news-hero-orb news-hero-orb-two"></div>
      <div class="news-shell news-hero-content">
        <p class="news-kicker"><span></span> CHÂU GIANG FOOD · TIN TỨC & SỰ KIỆN</p>
        <h1><em>Châu Giang Food</em></h1>
        <p class="news-hero-copy">
          Theo dõi những dấu mốc, hoạt động và câu chuyện mới nhất trên hành trình mang hương vị Việt vươn xa.
        </p>
        <a class="news-hero-link" href="#news-list">Khám phá bài viết <span aria-hidden="true">↓</span></a>
      </div>
      <div class="news-hero-stamp" aria-hidden="true">
        <span>QUALITY</span><strong>FROM<br />VIETNAM</strong><span>EST. 2006</span>
      </div>
    </section>

    <section id="news-list" class="news-shell news-content">
      <header class="news-section-heading">
        <div>
          <p class="news-section-kicker">GÓC NHÌN & CẬP NHẬT</p>
          <h2>Mới nhất từ chúng tôi</h2>
        </div>
        <div class="news-tabs" role="tablist" aria-label="Lọc loại bài viết">
          <button
            type="button"
            role="tab"
            :aria-selected="activeType === 'NEWS'"
            :class="{ 'is-active': activeType === 'NEWS' }"
            @click="changeType('NEWS')"
          >
            Tin tức
          </button>
          <button
            type="button"
            role="tab"
            :aria-selected="activeType === 'EVENT'"
            :class="{ 'is-active': activeType === 'EVENT' }"
            @click="changeType('EVENT')"
          >
            Sự kiện
          </button>
        </div>
      </header>

      <div v-if="loading" class="news-state" role="status">Đang tải bài viết...</div>
      <div v-else-if="errorMessage" class="news-state news-state-error" role="alert">
        <p>{{ errorMessage }}</p>
        <button type="button" @click="loadArticles">Thử lại</button>
      </div>
      <div v-else-if="articles.length" class="news-grid">
        <article
          v-for="(article, index) in articles"
          :key="article.id"
          class="news-card"
          :class="{ 'news-card-featured': index === 0 && page === 0 }"
        >
          <RouterLink class="news-card-image" :to="{ name: 'news-detail', params: { slug: article.slug } }">
            <img :src="imageUrl(article.imageUrl)" :alt="article.title" loading="lazy" />
            <span class="news-card-category">{{ article.eventType === 'EVENT' ? 'Sự kiện' : 'Tin tức' }}</span>
            <span v-if="article.featured" class="news-featured-label">Nổi bật</span>
          </RouterLink>
          <div class="news-card-body">
            <p class="news-card-date">{{ formatDate(article.publishedAt) }}</p>
            <h3>
              <RouterLink :to="{ name: 'news-detail', params: { slug: article.slug } }">
                {{ article.title }}
              </RouterLink>
            </h3>
            <p class="news-card-summary">{{ summaryText(article.summary) }}</p>
            <RouterLink class="news-read-more" :to="{ name: 'news-detail', params: { slug: article.slug } }">
              Đọc câu chuyện <span aria-hidden="true">↗</span>
            </RouterLink>
          </div>
        </article>
      </div>
      <div v-else class="news-state">Chưa có bài viết nào trong mục này.</div>

      <nav v-if="totalPages > 1 && !loading" class="news-pagination" aria-label="Phân trang bài viết">
        <button type="button" :disabled="page === 0" aria-label="Trang trước" @click="changePage(page - 1)">←</button>
        <span>{{ page + 1 }} <i>/</i> {{ totalPages }}</span>
        <button type="button" :disabled="page + 1 >= totalPages" aria-label="Trang sau" @click="changePage(page + 1)">→</button>
      </nav>
    </section>
  </main>
</template>

<style scoped>
.news-page {
  --news-green: #075b36;
  --news-lime: #a7cf52;
  --news-ink: #19332a;
  --news-muted: #68786f;
  color: var(--news-ink);
  background: #fbfcf8;
}

.news-shell {
  width: min(1180px, calc(100% - 48px));
  margin: 0 auto;
}

.news-hero {
  position: relative;
  min-height: 470px;
  display: flex;
  align-items: center;
  overflow: hidden;
  color: #fff;
  background:
    radial-gradient(ellipse at 82% 24%, rgba(166, 207, 82, .22), transparent 30%),
    linear-gradient(116deg, #073d2c 0%, #075b36 58%, #0c7143 100%);
}

.news-hero::after {
  position: absolute;
  right: -9%;
  bottom: -72%;
  width: min(760px, 75vw);
  aspect-ratio: 1;
  border: 1px solid rgba(255, 255, 255, .13);
  border-radius: 50%;
  box-shadow: 0 0 0 42px rgba(255, 255, 255, .035), 0 0 0 84px rgba(255, 255, 255, .025);
  content: "";
}

.news-hero-content {
  position: relative;
  z-index: 1;
  padding-top: 40px;
  padding-bottom: 48px;
}

.news-kicker,
.news-section-kicker {
  margin: 0 0 18px;
  color: var(--news-lime);
  font-size: .73rem;
  font-weight: 800;
  letter-spacing: .16em;
}

.news-kicker span {
  display: inline-block;
  width: 25px;
  height: 2px;
  margin: 0 8px 3px 0;
  background: var(--news-lime);
}

.news-hero h1 {
  max-width: 700px;
  margin: 0;
  font-size: clamp(2.8rem, 6.8vw, 5.7rem);
  font-weight: 700;
  letter-spacing: -.055em;
  line-height: .98;
}

.news-hero h1 em {
  color: var(--news-lime);
  font-family: Georgia, serif;
  font-weight: 400;
}

.news-hero-copy {
  max-width: 570px;
  margin: 24px 0 26px;
  color: rgba(255, 255, 255, .78);
  font-size: 1rem;
  line-height: 1.8;
}

.news-hero-link {
  display: inline-flex;
  align-items: center;
  gap: 20px;
  padding-bottom: 8px;
  border-bottom: 1px solid rgba(255, 255, 255, .55);
  color: #fff;
  font-size: .9rem;
  font-weight: 700;
  text-decoration: none;
}

.news-hero-link span {
  color: var(--news-lime);
  font-size: 1.1rem;
}

.news-hero-orb {
  position: absolute;
  z-index: 0;
  border-radius: 50%;
  background: rgba(167, 207, 82, .12);
  filter: blur(1px);
}

.news-hero-orb-one {
  top: -150px;
  right: 12%;
  width: 340px;
  height: 340px;
}

.news-hero-orb-two {
  right: 30%;
  bottom: -220px;
  width: 300px;
  height: 300px;
}

.news-hero-stamp {
  position: absolute;
  z-index: 1;
  right: max(6vw, calc((100vw - 1180px) / 2));
  bottom: 56px;
  display: grid;
  width: 126px;
  height: 126px;
  align-content: center;
  justify-items: center;
  border: 1px solid rgba(255, 255, 255, .45);
  border-radius: 50%;
  color: rgba(255, 255, 255, .72);
  font-size: .48rem;
  letter-spacing: .15em;
  transform: rotate(9deg);
}

.news-hero-stamp strong {
  margin: 6px 0;
  color: #fff;
  font-size: .95rem;
  letter-spacing: .08em;
  line-height: 1.05;
  text-align: center;
}

.news-content {
  padding-top: 78px;
  padding-bottom: 92px;
}

.news-section-heading {
  display: flex;
  align-items: end;
  justify-content: space-between;
  gap: 24px;
  margin-bottom: 28px;
}

.news-section-kicker {
  margin-bottom: 9px;
  color: #6e9a38;
}

.news-section-heading h2 {
  margin: 0;
  color: var(--news-ink);
  font-size: clamp(1.8rem, 3.5vw, 2.65rem);
  font-weight: 700;
  letter-spacing: -.04em;
}

.news-tabs {
  display: flex;
  gap: 6px;
  padding: 5px;
  border: 1px solid #e6ebe3;
  border-radius: 999px;
  background: #fff;
}

.news-tabs button {
  padding: 9px 18px;
  border: 0;
  border-radius: 999px;
  background: transparent;
  color: var(--news-muted);
  font: inherit;
  font-size: .84rem;
  font-weight: 700;
  cursor: pointer;
}

.news-tabs button.is-active {
  background: var(--news-green);
  color: #fff;
}

.news-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 22px;
}

.news-card {
  overflow: hidden;
  border: 1px solid #e9eee7;
  border-radius: 13px;
  background: #fff;
  transition: transform .22s ease, box-shadow .22s ease;
}

.news-card:hover {
  box-shadow: 0 18px 38px rgba(25, 51, 42, .1);
  transform: translateY(-4px);
}

.news-card-featured {
  grid-column: span 2;
  display: grid;
  grid-template-columns: 1.2fr 1fr;
}

.news-card-image {
  position: relative;
  display: block;
  min-height: 220px;
  overflow: hidden;
  background: #e8eee6;
}

.news-card-featured .news-card-image {
  min-height: 100%;
}

.news-card-image img {
  width: 100%;
  height: 100%;
  min-height: inherit;
  object-fit: cover;
  transition: transform .5s ease;
}

.news-card:hover .news-card-image img {
  transform: scale(1.035);
}

.news-card-category,
.news-featured-label {
  position: absolute;
  top: 14px;
  left: 14px;
  padding: 7px 11px;
  border-radius: 999px;
  background: rgba(255, 255, 255, .93);
  color: var(--news-green);
  font-size: .68rem;
  font-weight: 800;
}

.news-featured-label {
  right: 14px;
  left: auto;
  background: var(--news-lime);
  color: #23351e;
}

.news-card-body {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  min-height: 248px;
  padding: 22px;
}

.news-card-featured .news-card-body {
  justify-content: center;
  padding: clamp(22px, 3vw, 36px);
}

.news-card-date {
  margin: 0 0 11px;
  color: #809087;
  font-size: .75rem;
  font-weight: 600;
}

.news-card h3 {
  margin: 0;
  font-size: 1.16rem;
  font-weight: 700;
  letter-spacing: -.02em;
  line-height: 1.42;
}

.news-card-featured h3 {
  font-size: clamp(1.3rem, 2.4vw, 1.9rem);
}

.news-card h3 a {
  color: var(--news-ink);
  text-decoration: none;
}

.news-card h3 a:hover {
  color: var(--news-green);
}

.news-card-summary {
  display: -webkit-box;
  overflow: hidden;
  margin: 12px 0 18px;
  color: var(--news-muted);
  font-size: .88rem;
  line-height: 1.7;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
}

.news-card-featured .news-card-summary {
  -webkit-line-clamp: 4;
}

.news-read-more {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  margin-top: auto;
  color: var(--news-green);
  font-size: .8rem;
  font-weight: 800;
  text-decoration: none;
}

.news-read-more span {
  color: #82a942;
  font-size: 1rem;
}

.news-state {
  padding: 44px 20px;
  border: 1px dashed #d7e2d4;
  border-radius: 12px;
  color: var(--news-muted);
  text-align: center;
}

.news-state-error p {
  margin: 0 0 12px;
}

.news-state-error button {
  padding: 9px 17px;
  border: 0;
  border-radius: 999px;
  background: var(--news-green);
  color: #fff;
  font: inherit;
  font-weight: 700;
  cursor: pointer;
}

.news-pagination {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 20px;
  margin-top: 38px;
}

.news-pagination button {
  width: 40px;
  height: 40px;
  border: 1px solid #dfe7dc;
  border-radius: 50%;
  background: #fff;
  color: var(--news-green);
  font-size: 1rem;
  cursor: pointer;
}

.news-pagination button:disabled {
  color: #aab4aa;
  cursor: not-allowed;
}

.news-pagination span {
  color: var(--news-ink);
  font-size: .85rem;
  font-weight: 700;
}

.news-pagination i {
  padding: 0 5px;
  color: #aab4aa;
  font-style: normal;
}

@media (max-width: 850px) {
  .news-hero {
    min-height: 420px;
  }

  .news-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .news-card-featured {
    grid-column: span 2;
  }

  .news-hero-stamp {
    right: 32px;
    bottom: 30px;
    width: 98px;
    height: 98px;
  }
}

@media (max-width: 580px) {
  .news-shell {
    width: min(100% - 32px, 440px);
  }

  .news-hero {
    min-height: 460px;
  }

  .news-hero h1 {
    font-size: clamp(2.65rem, 13vw, 4rem);
  }

  .news-hero-copy {
    max-width: 90%;
    font-size: .92rem;
  }

  .news-hero-stamp {
    right: 20px;
    bottom: 18px;
    width: 78px;
    height: 78px;
    font-size: .36rem;
  }

  .news-hero-stamp strong {
    font-size: .72rem;
  }

  .news-content {
    padding-top: 54px;
    padding-bottom: 64px;
  }

  .news-section-heading {
    align-items: flex-start;
    flex-direction: column;
    gap: 18px;
  }

  .news-tabs {
    width: 100%;
  }

  .news-tabs button {
    flex: 1;
  }

  .news-grid {
    grid-template-columns: 1fr;
    gap: 16px;
  }

  .news-card-featured {
    grid-column: auto;
    display: block;
  }

  .news-card-featured .news-card-image {
    min-height: 230px;
  }

  .news-card-body,
  .news-card-featured .news-card-body {
    min-height: auto;
    padding: 20px;
  }
}
</style>
