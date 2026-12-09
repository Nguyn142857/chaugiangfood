<script setup lang="ts">
import DOMPurify from 'dompurify'
import { computed, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import newsFallbackImage from '../../../assets/social image - square/Bentre template_batcheditor_fotor (1).jpg'
import BanneImageNews1 from '../../../assets/social image - square/signature mail 1.jpg'
import BanneImageNews2 from '../../../assets/social image - square/signature mail 2.jpg'
import BanneImageNews3 from '../../../assets/social image - square/signature mail 3.jpg'
type NewsType = 'NEWS' | 'EVENT'
type NewsFilter = 'ALL' | NewsType

interface BannerSlide {
  image: string
  alt: string
  title: string
  description: string
}

const slides: BannerSlide[] = [
  {
    image: BanneImageNews1,
    alt: 'Chau Giang Food Banner 1',
    title: 'Chau Giang Food Processing Trade Co., Ltd.',
    description: 'Trusted beverage manufacturer & OEM/ODM private label partner in Vietnam.'
  },
  {
    image: BanneImageNews2,
    alt: 'Chau Giang Food Banner 2',
    title: 'Tropical Vibes in Every Sip',
    description: 'Delivering quality coconut water, fruit juices, and specialty drinks to global markets.'
  },
  {
    image: BanneImageNews3,
    alt: 'Chau Giang Food Banner 3',
    title: 'News & Events',
    description: 'Latest updates, exhibitions, and milestones from Chau Giang Beverage.'
  }
]


interface NewsCategory {
  slug: string
  label: string
  type: NewsType
}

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
  totalElements: number
}

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const route = useRoute()
const router = useRouter()
const articles = ref<NewsArticle[]>([])
const page = ref(0)
const totalPages = ref(0)
const loading = ref(false)
const errorMessage = ref('')
let articlesController: AbortController | null = null

const pageSize = 9
const categories: NewsCategory[] = [
  { slug: 'news', label: 'Tin tức', type: 'NEWS' },
  { slug: 'event', label: 'Sự kiện', type: 'EVENT' }
]
const activeCategorySlug = computed(() =>
  typeof route.params.category === 'string' ? route.params.category.toLowerCase() : ''
)
const activeCategory = computed(() =>
  categories.find((category) => category.slug === activeCategorySlug.value)
)
const activeType = computed<NewsFilter>(() => activeCategory.value?.type || 'ALL')

async function loadArticlesByType(type: NewsType, requiredCount: number, signal: AbortSignal) {
  const size = Math.min(Math.max(requiredCount, 1), 100)
  const articles: NewsArticle[] = []
  let totalPages = 1
  let totalElements = 0
  let pageNumber = 0

  while (articles.length < requiredCount && pageNumber < totalPages) {
    const params = new URLSearchParams({
      type,
      page: String(pageNumber),
      size: String(size)
    })
    const response = await fetch(`${apiBaseUrl}/api/news?${params}`, { signal })
    if (!response.ok) throw new Error('Unable to load news articles.')

    const result = await response.json() as PageResponse<NewsArticle>
    if (pageNumber === 0) {
      totalPages = result.totalPages
      totalElements = result.totalElements
    }
    articles.push(...result.content)
    pageNumber += 1
  }

  return { articles, totalElements }
}

async function loadArticles() {
  articlesController?.abort()
  const controller = new AbortController()
  articlesController = controller
  loading.value = true
  errorMessage.value = ''

  try {
    if (activeType.value === 'ALL') {
      const requiredCount = (page.value + 1) * pageSize
      const [news, events] = await Promise.all([
        loadArticlesByType('NEWS', requiredCount, controller.signal),
        loadArticlesByType('EVENT', requiredCount, controller.signal)
      ])
      const allArticles = [...news.articles, ...events.articles]
        .sort((left, right) =>
          new Date(right.publishedAt || 0).getTime() - new Date(left.publishedAt || 0).getTime()
        )

      articles.value = allArticles.slice(page.value * pageSize, (page.value + 1) * pageSize)
      totalPages.value = Math.ceil((news.totalElements + events.totalElements) / pageSize)
    } else {
      const params = new URLSearchParams({
        type: activeType.value,
        page: String(page.value),
        size: String(pageSize)
      })
      const response = await fetch(`${apiBaseUrl}/api/news?${params}`, { signal: controller.signal })
      if (!response.ok) throw new Error('Unable to load news articles.')
      const result = await response.json() as PageResponse<NewsArticle>
      articles.value = result.content
      totalPages.value = result.totalPages
    }
  } catch (error) {
    if (error instanceof DOMException && error.name === 'AbortError') return
    articles.value = []
    totalPages.value = 0
    errorMessage.value = 'Không thể tải bài viết lúc này. Vui lòng thử lại sau.'
  } finally {
    if (articlesController === controller) loading.value = false
  }
}

function changeCategory(slug?: string) {
  const params = slug ? { category: slug } : {}
  if ((slug || '') === activeCategorySlug.value) return
  void router.push({ name: 'blog', params })
}

function articleRoute(article: NewsArticle) {
  const category = categories.find((item) => item.type === article.eventType) || categories[0]
  return {
    name: 'news-detail',
    params: { category: category.slug, slug: article.slug }
  }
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

function useFallbackImage(event: Event) {
  const image = event.currentTarget
  if (image instanceof HTMLImageElement && image.getAttribute('src') !== newsFallbackImage) {
    image.src = newsFallbackImage
  }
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

watch(activeCategorySlug, (slug) => {
  if (slug && !activeCategory.value) {
    void router.replace({ name: 'blog' })
    return
  }

  page.value = 0
  void loadArticles()
}, { immediate: true })

onUnmounted(() => articlesController?.abort())
</script>

<template>
  <main class="news-page">
    <div id="cgNewsBannerCarousel" class="carousel slide cg-news-carousel" data-bs-ride="carousel"
      data-bs-interval="4500">
      <!-- Dấu chấm chuyển slide -->
      <div class="carousel-indicators">
        <button v-for="(_, index) in slides" :key="index" type="button" data-bs-target="#cgNewsBannerCarousel"
          :data-bs-slide-to="index" :class="{ active: index === 0 }" :aria-current="index === 0 ? 'true' : undefined"
          :aria-label="`Slide ${index + 1}`"></button>
      </div>

      <!-- Danh sách ảnh -->
      <div class="carousel-inner">
        <div v-for="(slide, index) in slides" :key="index" class="carousel-item" :class="{ active: index === 0 }">
          <img :src="slide.image" class="d-block w-100 cg-carousel-img" :alt="slide.alt" />
          <div class="carousel-caption d-none d-md-block cg-carousel-caption">
            <h5>{{ slide.title }}</h5>
            <p>{{ slide.description }}</p>
          </div>
        </div>
      </div>

      <!-- Nút điều hướng Trái / Phải -->
      <!-- <button class="carousel-control-prev" type="button" data-bs-target="#cgNewsBannerCarousel" data-bs-slide="prev">
        <span class="carousel-control-prev-icon" aria-hidden="true"></span>
        <span class="visually-hidden">Previous</span>
      </button>
      <button class="carousel-control-next" type="button" data-bs-target="#cgNewsBannerCarousel" data-bs-slide="next">
        <span class="carousel-control-next-icon" aria-hidden="true"></span>
        <span class="visually-hidden">Next</span>
      </button> -->
    </div>
    <section class="news-hero">
      <div class="news-shell news-hero-content">
        <p class="news-kicker">CHÂU GIANG FOOD</p>
        <h1>BLOG</h1>
      </div>
    </section>

    <section id="news-list" class="news-shell news-content">
      <nav class="news-tabs" role="tablist" aria-label="Lọc loại bài viết">
        <div class="news-tabs-track">
          <button type="button" role="tab" :aria-selected="activeType === 'ALL'"
            :class="{ 'is-active': activeType === 'ALL' }" @click="changeCategory()">
            Tất cả
          </button>
          <button v-for="category in categories" :key="category.slug" type="button" role="tab"
            :aria-selected="activeCategorySlug === category.slug"
            :class="{ 'is-active': activeCategorySlug === category.slug }" @click="changeCategory(category.slug)">
            {{ category.label }}
          </button>
        </div>
      </nav>

      <div v-if="loading" class="news-state" role="status">Đang tải bài viết...</div>
      <div v-else-if="errorMessage" class="news-state news-state-error" role="alert">
        <p>{{ errorMessage }}</p>
        <button type="button" @click="loadArticles">Thử lại</button>
      </div>
      <div v-else-if="articles.length" class="news-grid">
        <article v-for="article in articles" :key="article.id" class="news-card">
          <RouterLink class="news-card-image" :to="articleRoute(article)">
            <img :src="imageUrl(article.imageUrl)" :alt="article.title" loading="lazy" @error="useFallbackImage" />
            <span class="news-card-category">{{ article.eventType === 'EVENT' ? 'Sự kiện' : 'Tin tức' }}</span>
            <span v-if="article.featured" class="news-featured-label">Nổi bật</span>
          </RouterLink>
          <div class="news-card-body">
            <p class="news-card-date">{{ formatDate(article.publishedAt) }}</p>
            <h3>
              <RouterLink :to="articleRoute(article)">
                {{ article.title }}
              </RouterLink>
            </h3>
            <p class="news-card-summary">{{ summaryText(article.summary) }}</p>
            <!-- <RouterLink class="news-read-more" :to="articleRoute(article)">
              Đọc câu chuyện <span aria-hidden="true">↗</span>
            </RouterLink> -->
          </div>
        </article>
      </div>
      <div v-else class="news-state">Chưa có bài viết nào trong mục này.</div>

      <nav v-if="totalPages > 1 && !loading" class="news-pagination" aria-label="Phân trang bài viết">
        <button type="button" :disabled="page === 0" aria-label="Trang trước" @click="changePage(page - 1)">←</button>
        <span>{{ page + 1 }} <i>/</i> {{ totalPages }}</span>
        <button type="button" :disabled="page + 1 >= totalPages" aria-label="Trang sau"
          @click="changePage(page + 1)">→</button>
      </nav>
    </section>
  </main>
</template>

<style scoped>
.cg-news-carousel {
  width: 100%;
  max-width: 1440px;
  margin: 0 auto;
  overflow: hidden;
  background-color: #f6faf4;
}

.cg-carousel-img {
  height: 460px;
  object-fit: cover;
  object-position: center;
}

.cg-carousel-caption {
  background: rgba(5, 115, 59, 0.72);
  backdrop-filter: blur(4px);
  border-radius: 12px;
  padding: 14px 24px;
  bottom: 2.2rem;
}

.cg-carousel-caption h5 {
  font-weight: 700;
  margin-bottom: 4px;
}

.cg-carousel-caption p {
  font-size: 0.92rem;
  margin-bottom: 0;
}

@media (max-width: 768px) {
  .cg-carousel-img {
    height: 240px;
  }
}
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
  min-height: 235px;
  display: flex;
  align-items: end;
  justify-content: center;
  background: #fff;
}

.news-hero-content {
  padding-top: 48px;
  padding-bottom: 32px;
  text-align: center;
}

.news-kicker {
  margin: 0 0 8px;
  color: #6e9a38;
  font-size: .72rem;
  font-weight: 800;
  letter-spacing: .16em;
}

.news-hero h1 {
  margin: 0;
  color: var(--news-ink);
  font-size: clamp(2rem, 4vw, 2.8rem);
  font-weight: 800;
  letter-spacing: .02em;
}

.news-content {
  padding-top: 0;
  padding-bottom: 92px;
}

.news-tabs {
  overflow-x: auto;
  margin-bottom: 30px;
  border-bottom: 1px solid #e0e5e0;
  scrollbar-width: thin;
}

.news-tabs-track {
  display: flex;
  width: max-content;
  min-width: 100%;
  justify-content: center;
  gap: clamp(14px, 3vw, 40px);
}

.news-tabs button {
  position: relative;
  padding: 13px 4px 15px;
  border: 0;
  border-bottom: 2px solid transparent;
  background: transparent;
  color: var(--news-muted);
  font: inherit;
  font-size: .9rem;
  font-weight: 600;
  white-space: nowrap;
  cursor: pointer;
}

.news-tabs button.is-active {
  border-bottom-color: #b94545;
  color: #b94545;
}

.news-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 26px;
}

.news-card {
  overflow: hidden;
  background: transparent;
}

.news-card:hover {
  transform: translateY(-3px);
}

.news-card-image {
  position: relative;
  display: block;
  aspect-ratio: 16 / 9;
  overflow: hidden;
  border-radius: 12px;
  background: #e8eee6;
}

.news-card-image img {
  display: block;
  width: 100%;
  height: 100%;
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
  min-height: 220px;
  padding: 16px 0 8px;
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
    min-height: 210px;
  }

  .news-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 580px) {
  .news-shell {
    width: min(100% - 32px, 440px);
  }

  .news-hero {
    min-height: 190px;
  }

  .news-hero h1 {
    font-size: clamp(2rem, 13vw, 3rem);
  }

  .news-content {
    padding-top: 0;
    padding-bottom: 64px;
  }

  .news-tabs {
    width: 100%;
  }

  .news-tabs-track {
    justify-content: flex-start;
  }

  .news-grid {
    grid-template-columns: 1fr;
    gap: 16px;
  }

  .news-card-body {
    min-height: auto;
    padding: 14px 0 4px;
  }
}
</style>
