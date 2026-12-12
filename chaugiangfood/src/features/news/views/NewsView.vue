<script setup lang="ts">
import DOMPurify from 'dompurify'
import { computed, onUnmounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useI18n } from 'vue-i18n'
import newsBannerBg from '../../../../public/public/images/customer_information/customer_imformation.png'
import newsFallbackImage from '../../../assets/social image - square/Bentre template_batcheditor_fotor (1).jpg'
import BanneImageNews1 from '../../../assets/social image - square/signature mail 1.jpg'
import BanneImageNews2 from '../../../assets/social image - square/signature mail 2.jpg'
import BanneImageNews3 from '../../../assets/social image - square/signature mail 3.jpg'
import { breadcrumbState } from '../../../utils/breadcrumbState'

type NewsType = 'NEWS' | 'EVENT'
type NewsFilter = 'ALL' | NewsType

interface BannerSlide {
  image: string
  alt: string
  tag: string
  title: string
  description: string
}

const slides: BannerSlide[] = [
  {
    image: BanneImageNews1,
    alt: 'Chau Giang Food Banner 1',
    tag: 'CHAU GIANG BEVERAGE',
    title: 'Chau Giang Food Processing Trade Co., Ltd.',
    description: 'Trusted beverage manufacturer & OEM/ODM private label partner in Vietnam.'
  },
  {
    image: BanneImageNews2,
    alt: 'Chau Giang Food Banner 2',
    tag: 'GLOBAL QUALITY',
    title: 'Tropical Vibes in Every Sip',
    description: 'Delivering quality coconut water, fruit juices, and specialty drinks to global markets.'
  },
  {
    image: BanneImageNews3,
    alt: 'Chau Giang Food Banner 3',
    tag: 'INSIGHTS & MILESTONES',
    title: 'News & Events',
    description: 'Latest updates, international exhibitions, and milestones from Chau Giang Beverage.'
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
  titleEn?: string
  slug: string
  summary?: string
  summaryEn?: string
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
const { locale, t } = useI18n()

const articles = ref<NewsArticle[]>([])
const page = ref(0)
const totalPages = ref(0)
const loading = ref(false)
const errorMessage = ref('')
const searchQuery = ref('')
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

function articleTitle(article: NewsArticle) {
  return locale.value === 'en' && article.titleEn ? article.titleEn : article.title
}

function articleSummary(article: NewsArticle) {
  return locale.value === 'en' && article.summaryEn ? article.summaryEn : article.summary
}

function categoryLabel(category: NewsCategory) {
  if (locale.value === 'en') return category.type === 'NEWS' ? 'News' : 'Events'
  if (locale.value === 'cn') return category.type === 'NEWS' ? '新闻' : '活动'
  return category.label
}

function newsTypeLabel(type: NewsType) {
  if (locale.value === 'en') return type === 'EVENT' ? 'Event' : 'News'
  if (locale.value === 'cn') return type === 'EVENT' ? '活动' : '新闻'
  return type === 'EVENT' ? 'Sự kiện' : 'Tin tức'
}

const visibleArticles = computed(() => {
  const keyword = searchQuery.value.trim().toLowerCase()
  if (!keyword) return articles.value
  return articles.value.filter((article) => {
    const title = article.title.toLowerCase()
    const summary = summaryText(article.summary).toLowerCase()
    return title.includes(keyword) || summary.includes(keyword)
  })
})

const spotlightArticle = computed(() => {
  if (page.value !== 0 || searchQuery.value.trim() || visibleArticles.value.length < 4) {
    return null
  }
  return visibleArticles.value.find((item) => item.featured) || visibleArticles.value[0]
})

const gridArticles = computed(() => {
  if (!spotlightArticle.value) return visibleArticles.value
  return visibleArticles.value.filter((item) => item.id !== spotlightArticle.value?.id)
})

async function loadArticlesByType(type: NewsType, requiredCount: number, signal: AbortSignal) {
  const size = Math.min(Math.max(requiredCount, 1), 100)
  const collected: NewsArticle[] = []
  let pages = 1
  let totalElements = 0
  let pageNumber = 0

  while (collected.length < requiredCount && pageNumber < pages) {
    const params = new URLSearchParams({
      type,
      page: String(pageNumber),
      size: String(size)
    })
    const response = await fetch(`${apiBaseUrl}/api/news?${params}`, { signal })
    if (!response.ok) throw new Error('Unable to load news articles.')

    const result = (await response.json()) as PageResponse<NewsArticle>
    if (pageNumber === 0) {
      pages = result.totalPages
      totalElements = result.totalElements
    }
    collected.push(...result.content)
    pageNumber += 1
  }

  return { articles: collected, totalElements }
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
      const allArticles = [...news.articles, ...events.articles].sort(
        (left, right) =>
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
      const result = (await response.json()) as PageResponse<NewsArticle>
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
  searchQuery.value = ''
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
  document.getElementById('news-list')?.scrollIntoView({ behavior: 'smooth', block: 'start' })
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
    : new Intl.DateTimeFormat(
      locale.value === 'vi' ? 'vi-VN' : locale.value === 'cn' ? 'zh-CN' : 'en-US',
      { day: '2-digit', month: 'long', year: 'numeric' }
    ).format(date)
}

function summaryText(value?: string) {
  return value
    ? DOMPurify.sanitize(value, { ALLOWED_TAGS: [], ALLOWED_ATTR: [] })
    : 'Cùng khám phá thêm những tin tức mới nhất từ Châu Giang Food.'
}

watch(
  activeCategorySlug,
  (slug) => {
    if (slug && !activeCategory.value) {
      void router.replace({ name: 'blog' })
      return
    }

    page.value = 0
    breadcrumbState.currentLabel = activeCategory.value
      ? categoryLabel(activeCategory.value)
      : t('common.all')
    void loadArticles()
  },
  { immediate: true }
)

onUnmounted(() => {
  articlesController?.abort()
  breadcrumbState.currentLabel = ''
})
</script>

<template>
  <main class="news-page">
    <!-- ===== HERO EDITORIAL ===== -->
    <section
      class="news-hero"
      :style="{ '--news-hero-bg': `url(${newsBannerBg})` }"
    >
      <div class="news-hero-grain" aria-hidden="true"></div>
      <div class="news-shell news-hero-inner">
        <div class="news-hero-text">
          <p class="news-kicker">
            <span class="dot"></span> CHÂU GIANG FOOD · INSIGHTS
          </p>
          <h1>
            {{ t('news.title') }}
            <span class="hero-accent">.</span>
          </h1>
          <p class="news-subtitle">{{ t('news.subtitle') }}</p>
        </div>

        <!-- Collage 3 ảnh bất đối xứng -->
        <div class="news-hero-collage" aria-hidden="true">
          <figure
            v-for="(slide, index) in slides"
            :key="index"
            class="collage-item"
            :class="`collage-item-${index + 1}`"
          >
            <img :src="slide.image" :alt="slide.alt" />
            <figcaption>
              <span class="collage-tag">{{ slide.tag }}</span>
              <strong>{{ slide.title }}</strong>
            </figcaption>
          </figure>
        </div>
      </div>
    </section>

    <!-- ===== STICKY TOOLBAR ===== -->
    <section class="news-toolbar-wrap">
      <div class="news-shell news-toolbar">
        <nav class="news-tabs" role="tablist" :aria-label="t('news.filter')">
          <button
            type="button"
            role="tab"
            :aria-selected="activeType === 'ALL'"
            :class="{ 'is-active': activeType === 'ALL' }"
            @click="changeCategory()"
          >
            {{ t('common.all') }}
          </button>
          <button
            v-for="category in categories"
            :key="category.slug"
            type="button"
            role="tab"
            :aria-selected="activeCategorySlug === category.slug"
            :class="{ 'is-active': activeCategorySlug === category.slug }"
            @click="changeCategory(category.slug)"
          >
            {{ categoryLabel(category) }}
          </button>
        </nav>

        <label class="news-search">
          <i class="bi bi-search" aria-hidden="true"></i>
          <input
            v-model="searchQuery"
            type="search"
            :placeholder="t('news.search')"
            :aria-label="t('news.search')"
          />
          <kbd v-if="searchQuery" @click="searchQuery = ''">×</kbd>
        </label>
      </div>
    </section>

    <!-- ===== CONTENT ===== -->
    <section id="news-list" class="news-shell news-content">
      <!-- Loading -->
      <div v-if="loading" class="news-state" role="status">
        <div class="news-spinner" aria-hidden="true"></div>
        <span>{{ t('news.loading') }}</span>
      </div>

      <!-- Error -->
      <div v-else-if="errorMessage" class="news-state news-state-error" role="alert">
        <p>{{ errorMessage }}</p>
        <button type="button" @click="loadArticles">{{ t('common.retry') }}</button>
      </div>

      <template v-else-if="visibleArticles.length">
        <!-- SPOTLIGHT — full-bleed editorial -->
        <article v-if="spotlightArticle" class="news-spotlight">
          <RouterLink class="spotlight-media" :to="articleRoute(spotlightArticle)">
            <img
              :src="imageUrl(spotlightArticle.imageUrl)"
              :alt="articleTitle(spotlightArticle)"
              @error="useFallbackImage"
            />
            <div class="spotlight-gradient"></div>
            <div class="spotlight-badges">
              <span class="badge-type">{{ newsTypeLabel(spotlightArticle.eventType) }}</span>
              <span class="badge-featured">{{ t('common.featured') }}</span>
            </div>
            <div class="spotlight-body">
              <p class="news-card-date">
                <i class="bi bi-calendar3"></i>
                <span>{{ formatDate(spotlightArticle.publishedAt) }}</span>
              </p>
              <h2>{{ articleTitle(spotlightArticle) }}</h2>
              <p class="spotlight-summary">{{ summaryText(articleSummary(spotlightArticle)) }}</p>
              <span class="spotlight-cta">
                {{ t('news.readArticle') }} <span aria-hidden="true">→</span>
              </span>
            </div>
          </RouterLink>
        </article>

        <!-- GRID -->
        <div v-if="gridArticles.length" class="news-grid">
          <article
            v-for="(article, index) in gridArticles"
            :key="article.id"
            class="news-card"
            :class="{ 'news-card-wide': index === 0 && gridArticles.length >= 4 }"
          >
            <RouterLink class="news-card-image" :to="articleRoute(article)">
              <img
                :src="imageUrl(article.imageUrl)"
                :alt="articleTitle(article)"
                loading="lazy"
                @error="useFallbackImage"
              />
              <span class="news-card-category">{{ newsTypeLabel(article.eventType) }}</span>
              <span v-if="article.featured" class="news-featured-label">
                ★ {{ t('common.featured') }}
              </span>
            </RouterLink>

            <div class="news-card-body">
              <p class="news-card-date">
                <i class="bi bi-calendar3"></i>
                <span>{{ formatDate(article.publishedAt) }}</span>
              </p>
              <h3>
                <RouterLink :to="articleRoute(article)">{{ articleTitle(article) }}</RouterLink>
              </h3>
              <p class="news-card-summary">{{ summaryText(articleSummary(article)) }}</p>
              <RouterLink class="news-read-more" :to="articleRoute(article)">
                <span>Đọc chi tiết</span>
                <span class="arrow" aria-hidden="true">→</span>
              </RouterLink>
            </div>
          </article>
        </div>
      </template>

      <!-- Empty -->
      <div v-else class="news-state">
        <div class="empty-icon">📰</div>
        <p>Chưa có bài viết nào phù hợp trong mục này.</p>
      </div>

      <!-- Pagination -->
      <nav v-if="totalPages > 1 && !loading" class="news-pagination" aria-label="Phân trang bài viết">
        <button
          type="button"
          :disabled="page === 0"
          aria-label="Trang trước"
          @click="changePage(page - 1)"
        >
          ←
        </button>
        <span>Trang <strong>{{ page + 1 }}</strong> / {{ totalPages }}</span>
        <button
          type="button"
          :disabled="page + 1 >= totalPages"
          aria-label="Trang sau"
          @click="changePage(page + 1)"
        >
          →
        </button>
      </nav>
    </section>

  </main>
</template>

<style scoped>
.news-page {
  --news-green: #05733b;
  --news-green-dark: #043d22;
  --news-lime: #8cc540;
  --news-lime-soft: #d8f59a;
  --news-ink: #10281d;
  --news-muted: #5b6e63;
  --news-border: #e3ece1;
  --news-surface: #f6faf3;
  --news-cream: #fbfdf8;
  color: var(--news-ink);
  background: #ffffff;
  font-feature-settings: "ss01", "cv11";
}

.news-shell {
  width: min(1620px, calc(100% - 48px));
  margin: 0 auto;
}

/* ============ HERO ============ */
.news-hero {
  position: relative;
  padding: 76px 0 60px;
  background:
    linear-gradient(
      180deg,
      rgba(255, 255, 255, 0.85) 0%,
      rgba(246, 250, 243, 0.25) 50%,
      rgba(4, 35, 19, 0.78) 100%
    ),
    radial-gradient(1000px 380px at 15% -10%, rgba(140, 197, 64, 0.2), transparent 60%),
    radial-gradient(800px 400px at 100% 0%, rgba(5, 115, 59, 0.12), transparent 55%),
    var(--news-hero-bg) center / cover no-repeat;
  overflow: hidden;
}

.news-hero-grain {
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(rgba(5, 115, 59, 0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(5, 115, 59, 0.04) 1px, transparent 1px);
  background-size: 48px 48px;
  mask-image: radial-gradient(ellipse at 50% 0%, #000 30%, transparent 75%);
  pointer-events: none;
}

.news-hero-inner {
  position: relative;
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 1.05fr);
  align-items: center;
  gap: 56px;
}

.news-hero-text { max-width: 580px; }

.news-kicker {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  margin: 0 0 18px;
  padding: 6px 12px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.88);
  color: var(--news-green);
  font-size: 0.78rem;
  font-weight: 800;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  box-shadow: 0 4px 14px rgba(4, 35, 19, 0.08);
}

.news-kicker .dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: var(--news-lime);
  box-shadow: 0 0 0 4px rgba(140, 197, 64, 0.22);
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { box-shadow: 0 0 0 4px rgba(140, 197, 64, 0.22); }
  50%      { box-shadow: 0 0 0 8px rgba(140, 197, 64, 0.08); }
}

.news-hero h1 {
  margin: 0 0 20px;
  font-size: clamp(2.9rem, 5.8vw, 4.75rem);
  font-weight: 900;
  line-height: 1.02;
  letter-spacing: -0.035em;
  color: var(--news-green-dark);
  -webkit-text-stroke: 3px rgba(255, 255, 255, 0.96);
  paint-order: stroke fill;
  text-shadow:
    0 6px 24px rgba(255, 255, 255, 0.9),
    0 12px 32px rgba(4, 35, 19, 0.22);
}

.hero-accent {
  color: var(--news-lime);
  -webkit-text-stroke: 3px var(--news-green-dark);
  paint-order: stroke fill;
}

.news-subtitle {
  margin: 0;
  color: var(--news-ink);
  font-size: clamp(1.06rem, 1.45vw, 1.24rem);
  font-weight: 600;
  line-height: 1.68;
  -webkit-text-stroke: 0.6px rgba(255, 255, 255, 0.85);
  paint-order: stroke fill;
  text-shadow:
    0 2px 12px rgba(255, 255, 255, 0.95),
    0 6px 20px rgba(4, 35, 19, 0.16);
}

/* Collage 3 ảnh */
.news-hero-collage {
  position: relative;
  display: grid;
  grid-template-columns: repeat(6, 1fr);
  grid-template-rows: repeat(6, 1fr);
  gap: 14px;
  height: 460px;
}

.collage-item {
  position: relative;
  margin: 0;
  overflow: hidden;
  border-radius: 18px;
  background: #dfe9dd;
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.14);
  transition: transform 0.5s ease;
}

.collage-item img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.7s ease;
}

.collage-item:hover img { transform: scale(1.06); }

.collage-item-1 {
  grid-column: 1 / 5;
  grid-row: 1 / 5;
  z-index: 3;
}
.collage-item-2 {
  grid-column: 4 / 7;
  grid-row: 2 / 5;
  z-index: 2;
  margin-top: 28px;
}
.collage-item-3 {
  grid-column: 2 / 6;
  grid-row: 5 / 7;
  z-index: 1;
  margin-left: 22px;
}

.collage-item figcaption {
  position: absolute;
  inset: auto 0 0 0;
  padding: 14px 16px;
  background: linear-gradient(to top, rgba(4, 61, 34, 0.9), transparent);
  color: #fff;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.collage-tag {
  font-size: 0.62rem;
  font-weight: 800;
  letter-spacing: 0.14em;
  color: var(--news-lime-soft);
}

.collage-item figcaption strong {
  font-size: 0.84rem;
  font-weight: 700;
  line-height: 1.3;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

/* ============ STICKY TOOLBAR ============ */
.news-toolbar-wrap {
  position: sticky;
  top: 0;
  z-index: 20;
  padding: 14px 0;
  background: rgba(255, 255, 255, 0.85);
  backdrop-filter: saturate(180%) blur(14px);
  /* border-bottom: 1px solid var(--news-border); */
}

.news-toolbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
}

.news-tabs {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 4px;
  border-radius: 999px;
  background: var(--news-surface);
  border: 1px solid var(--news-border);
}

.news-tabs button {
  padding: 8px 18px;
  border: 0;
  border-radius: 999px;
  background: transparent;
  color: var(--news-muted);
  font: inherit;
  font-size: 0.86rem;
  font-weight: 700;
  white-space: nowrap;
  cursor: pointer;
  transition: all 0.2s ease;
}

.news-tabs button:hover { color: var(--news-green); }

.news-tabs button.is-active {
  background: var(--news-green);
  color: #fff;
  box-shadow: 0 6px 16px rgba(5, 115, 59, 0.28);
}

.news-search {
  position: relative;
  min-width: 280px;
  flex: 0 1 340px;
  display: block;
}

.news-search i {
  position: absolute;
  top: 50%;
  left: 15px;
  transform: translateY(-50%);
  color: #7d8e84;
  font-size: 0.9rem;
  pointer-events: none;
}

.news-search input {
  width: 100%;
  padding: 11px 40px 11px 40px;
  border: 1px solid var(--news-border);
  border-radius: 999px;
  background: #fff;
  color: var(--news-ink);
  font: inherit;
  font-size: 0.88rem;
  transition: all 0.2s ease;
}

.news-search input:focus {
  outline: none;
  border-color: var(--news-lime);
  box-shadow: 0 0 0 3px rgba(140, 197, 64, 0.22);
}

.news-search kbd {
  position: absolute;
  top: 50%;
  right: 12px;
  transform: translateY(-50%);
  width: 22px;
  height: 22px;
  display: grid;
  place-items: center;
  border-radius: 50%;
  background: #eef4eb;
  color: var(--news-muted);
  font-size: 0.85rem;
  font-weight: 700;
  cursor: pointer;
}

/* ============ CONTENT ============ */
.news-content {
  padding-top: 48px;
  padding-bottom: 96px;
}

/* ============ SPOTLIGHT (editorial full-bleed) ============ */
.news-spotlight {
  display: block;
  position: relative;
  margin-bottom: 44px;
  border-radius: 24px;
  overflow: hidden;
  background: var(--news-green-dark);
  box-shadow: 0 24px 60px rgba(5, 115, 59, 0.18);
  transition: transform 0.3s ease, box-shadow 0.3s ease;
}

.news-spotlight:hover {
  transform: translateY(-4px);
  box-shadow: 0 32px 72px rgba(5, 115, 59, 0.24);
}

.spotlight-media {
  display: block;
  position: relative;
  aspect-ratio: 16 / 8.2;
  color: #fff;
  text-decoration: none;
}

.spotlight-media img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.7s ease;
}

.news-spotlight:hover .spotlight-media img { transform: scale(1.04); }

.spotlight-gradient {
  position: absolute;
  inset: 0;
  background:
    linear-gradient(180deg, rgba(0,0,0,0) 30%, rgba(4, 40, 23, 0.85) 100%),
    linear-gradient(90deg, rgba(4, 40, 23, 0.55) 0%, transparent 55%);
}

.spotlight-badges {
  position: absolute;
  top: 22px;
  left: 22px;
  display: flex;
  gap: 8px;
  z-index: 2;
}

.badge-type,
.badge-featured {
  padding: 7px 14px;
  border-radius: 999px;
  font-size: 0.72rem;
  font-weight: 800;
  letter-spacing: 0.04em;
}

.badge-type {
  background: rgba(255, 255, 255, 0.94);
  color: var(--news-green);
}

.badge-featured {
  background: var(--news-lime);
  color: #15331d;
}

.spotlight-body {
  position: absolute;
  inset: auto 0 0 0;
  padding: clamp(24px, 4vw, 48px);
  max-width: 780px;
  z-index: 2;
  color: #fff;
}

.spotlight-body .news-card-date {
  color: rgba(255, 255, 255, 0.82);
  margin-bottom: 14px;
}

.spotlight-body .news-card-date i { color: var(--news-lime-soft); }

.spotlight-body h2 {
  margin: 0 0 14px;
  font-size: clamp(1.5rem, 3vw, 2.4rem);
  font-weight: 800;
  line-height: 1.15;
  letter-spacing: -0.025em;
}

.spotlight-summary {
  margin: 0 0 22px;
  color: rgba(255, 255, 255, 0.85);
  font-size: 0.98rem;
  line-height: 1.65;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.spotlight-cta {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 12px 22px;
  border-radius: 999px;
  background: #fff;
  color: var(--news-green);
  font-size: 0.86rem;
  font-weight: 800;
  transition: transform 0.2s ease, background-color 0.2s ease;
}

.news-spotlight:hover .spotlight-cta {
  background: var(--news-lime);
  color: #15331d;
  transform: translateX(3px);
}

/* ============ GRID (bento) ============ */
.news-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 22px;
}

.news-card-wide {
  grid-column: span 2;
}

.news-card {
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--news-border);
  border-radius: 20px;
  background: #fff;
  box-shadow: 0 4px 16px rgba(24, 50, 38, 0.04);
  transition: transform 0.3s ease, box-shadow 0.3s ease, border-color 0.3s ease;
}

.news-card:hover {
  transform: translateY(-6px);
  border-color: #b7d996;
  box-shadow: 0 20px 44px rgba(5, 115, 59, 0.12);
}

.news-card-image {
  position: relative;
  display: block;
  aspect-ratio: 16 / 10;
  overflow: hidden;
  background: #eef3ec;
}

.news-card-wide .news-card-image { aspect-ratio: 16 / 7.5; }

.news-card-image img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.7s ease;
}

.news-card:hover .news-card-image img { transform: scale(1.06); }

.news-card-category,
.news-featured-label {
  position: absolute;
  top: 14px;
  left: 14px;
  padding: 6px 12px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.96);
  color: var(--news-green);
  font-size: 0.7rem;
  font-weight: 800;
  letter-spacing: 0.04em;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.news-featured-label {
  right: 14px;
  left: auto;
  background: var(--news-lime);
  color: #16331e;
}

.news-card-body {
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: 22px 24px 24px;
}

.news-card-wide .news-card-body { padding: 26px 28px 28px; }

.news-card-date {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin: 0 0 12px;
  color: #77897f;
  font-size: 0.78rem;
  font-weight: 600;
}

.news-card-date i { color: var(--news-lime); }

.news-card h3 {
  margin: 0 0 12px;
  font-size: 1.15rem;
  font-weight: 800;
  letter-spacing: -0.015em;
  line-height: 1.36;
}

.news-card-wide h3 { font-size: 1.4rem; }

.news-card h3 a {
  color: var(--news-ink);
  text-decoration: none;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  transition: color 0.2s ease;
}

.news-card h3 a:hover { color: var(--news-green); }

.news-card-summary {
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
  margin: 0 0 18px;
  color: var(--news-muted);
  font-size: 0.9rem;
  line-height: 1.65;
}

.news-read-more {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin-top: auto;
  padding-top: 14px;
  border-top: 1px solid #f0f4ef;
  color: var(--news-green);
  font-size: 0.84rem;
  font-weight: 800;
  text-decoration: none;
}

.news-read-more .arrow {
  color: var(--news-lime);
  transition: transform 0.25s ease;
}

.news-card:hover .news-read-more .arrow { transform: translateX(5px); }

/* ============ STATES ============ */
.news-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  padding: 72px 24px;
  border: 1px dashed #cddbcb;
  border-radius: 20px;
  background: var(--news-surface);
  color: var(--news-muted);
  text-align: center;
}

.empty-icon { font-size: 2.4rem; opacity: 0.7; }

.news-spinner {
  width: 34px;
  height: 34px;
  border: 3px solid #dce8d8;
  border-top-color: var(--news-green);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin { to { transform: rotate(360deg); } }

.news-state-error button {
  padding: 10px 20px;
  border: 0;
  border-radius: 999px;
  background: var(--news-green);
  color: #fff;
  font: inherit;
  font-size: 0.86rem;
  font-weight: 700;
  cursor: pointer;
}

/* ============ PAGINATION ============ */
.news-pagination {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 18px;
  margin-top: 52px;
}

.news-pagination button {
  width: 46px;
  height: 46px;
  border: 1px solid var(--news-border);
  border-radius: 50%;
  background: #fff;
  color: var(--news-green);
  font-size: 1rem;
  font-weight: 700;
  cursor: pointer;
  transition: all 0.2s ease;
}

.news-pagination button:hover:not(:disabled) {
  background: var(--news-green);
  border-color: var(--news-green);
  color: #fff;
  transform: scale(1.06);
}

.news-pagination button:disabled { opacity: 0.4; cursor: not-allowed; }

.news-pagination span { color: var(--news-muted); font-size: 0.9rem; }
.news-pagination strong { color: var(--news-ink); font-weight: 800; }

/* ============ CTA BAND ============ */
.news-cta {
  padding: 64px 0;
  background:
    radial-gradient(600px 300px at 100% 0%, rgba(140, 197, 64, 0.22), transparent 60%),
    linear-gradient(120deg, var(--news-green-dark) 0%, var(--news-green) 100%);
  color: #fff;
}

.news-cta-inner {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 32px;
}

.news-cta .news-kicker { color: var(--news-lime-soft); }
.news-cta .news-kicker .dot { background: var(--news-lime-soft); }

.news-cta h2 {
  margin: 0 0 8px;
  font-size: clamp(1.5rem, 2.6vw, 2rem);
  font-weight: 800;
  letter-spacing: -0.02em;
}

.news-cta p { margin: 0; color: rgba(255, 255, 255, 0.82); font-size: 0.94rem; }

.news-cta-form {
  display: flex;
  gap: 8px;
  flex: 0 1 420px;
  min-width: 280px;
  padding: 6px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.12);
  border: 1px solid rgba(255, 255, 255, 0.22);
  backdrop-filter: blur(8px);
}

.news-cta-form input {
  flex: 1;
  padding: 12px 18px;
  border: 0;
  border-radius: 999px;
  background: transparent;
  color: #fff;
  font: inherit;
  font-size: 0.9rem;
}

.news-cta-form input::placeholder { color: rgba(255, 255, 255, 0.6); }
.news-cta-form input:focus { outline: none; }

.news-cta-form button {
  padding: 12px 22px;
  border: 0;
  border-radius: 999px;
  background: var(--news-lime);
  color: #15331d;
  font: inherit;
  font-size: 0.88rem;
  font-weight: 800;
  cursor: pointer;
  transition: background-color 0.2s ease, transform 0.2s ease;
}

.news-cta-form button:hover {
  background: var(--news-lime-soft);
  transform: translateX(2px);
}

/* ============ RESPONSIVE ============ */
@media (max-width: 1024px) {
  .news-hero-inner { grid-template-columns: 1fr; gap: 36px; }
  .news-hero-collage { height: 380px; }
  .news-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .news-card-wide { grid-column: span 2; }
}

@media (max-width: 640px) {
  .news-hero { padding: 48px 0 32px; }
  .news-hero-collage { height: 300px; }
  .collage-item-2 { margin-top: 18px; }
  .collage-item-3 { margin-left: 12px; }
  .news-shell { width: calc(100% - 32px); }
  .news-toolbar { flex-direction: column; align-items: stretch; }
  .news-tabs { justify-content: center; overflow-x: auto; }
  .news-search { min-width: 100%; }
  .spotlight-body { padding: 22px 20px; }
  .spotlight-media { aspect-ratio: 4 / 5; }
  .news-grid { grid-template-columns: 1fr; gap: 18px; }
  .news-card-wide { grid-column: span 1; }
  .news-cta-inner { flex-direction: column; align-items: stretch; }
  .news-cta-form { min-width: 0; }
}
</style>