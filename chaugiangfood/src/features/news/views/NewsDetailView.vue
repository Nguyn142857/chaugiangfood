<script setup lang="ts">
import DOMPurify from 'dompurify'
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import newsFallbackImage from '../../../assets/social image - square/Bentre template_batcheditor_fotor (1).jpg'
import { getNewsArticle, getNewsImageUrl, getNewsPage } from '../../../services/news'
import { absoluteUrl, setPageSeo, setStructuredData } from '../../../seo/seo'
import { localizedText } from '../../../utils/localizedContent'
import { loadNewsContentTypes, newsContentTypeName, newsContentTypeSlug } from '../newsContentTypes'

interface NewsArticle {
  id: number
  title: string
  titleEn?: string
  titleZh?: string
  slug: string
  summary?: string
  summaryEn?: string
  summaryZh?: string
  content?: string
  contentEn?: string
  contentZh?: string
  imageUrl?: string
  seoTitle?: string
  seoTitleEn?: string
  seoTitleZh?: string
  seoDescription?: string
  seoDescriptionEn?: string
  seoDescriptionZh?: string
  /** Mã loại nội dung (VD NEWS, EVENT) */
  eventType: string
  publishedAt?: string
}

interface RecentNews {
  id: number
  title: string
  titleEn?: string
  titleZh?: string
  slug: string
  summary?: string
  summaryEn?: string
  summaryZh?: string
  imageUrl?: string
  /** Mã loại nội dung (VD NEWS, EVENT) */
  eventType: string
  publishedAt?: string
}

interface PageResult<T> {
  content: T[]
}

interface TocSubItem {
  id: string
  title: string
}

interface TocGroupItem {
  id: string
  title: string
  kind: 'heading' | 'note'
  children: TocSubItem[]
}

const route = useRoute()
const { locale, t } = useI18n()
const article = ref<NewsArticle | null>(null)
const recentPosts = ref<RecentNews[]>([])
const recommendedPosts = ref<RecentNews[]>([])
const loading = ref(true)
const recentLoading = ref(true)
const errorMessage = ref('')
const recentErrorMessage = ref('')
const openGroups = ref<Record<string, boolean>>({})
let articleController: AbortController | null = null
let recentController: AbortController | null = null
let highlightTimeout: number | null = null

function categorySlug(eventType: NewsArticle['eventType']) {
  return newsContentTypeSlug(eventType)
}

function articleRoute(post: RecentNews) {
  return {
    name: 'news-detail',
    params: { category: categorySlug(post.eventType), slug: post.slug }
  }
}

function recommendedTitle(post: RecentNews) {
  return localizedText(locale.value, {
    vi: post.title, en: post.titleEn, zh: post.titleZh
  })
}

function recommendedSummary(post: RecentNews) {
  const summary = localizedText(locale.value, {
    vi: post.summary, en: post.summaryEn, zh: post.summaryZh
  })
  return summary ? DOMPurify.sanitize(summary, { ALLOWED_TAGS: [], ALLOWED_ATTR: [] }) : ''
}

function newsTypeLabel(eventType: RecentNews['eventType']) {
  return newsContentTypeName(eventType, locale.value)
}

const articleTitle = computed(() =>
  article.value ? localizedText(locale.value, {
    vi: article.value.title, en: article.value.titleEn,
    zh: article.value.titleZh
  }) : ''
)
const articleSummary = computed(() =>
  article.value ? localizedText(locale.value, {
    vi: article.value.summary, en: article.value.summaryEn,
    zh: article.value.summaryZh
  }) : ''
)
const articleContent = computed(() =>
  article.value ? localizedText(locale.value, {
    vi: article.value.content, en: article.value.contentEn,
    zh: article.value.contentZh
  }) || articleSummary.value : articleSummary.value
)
const safeSummary = computed(() => DOMPurify.sanitize(articleSummary.value))

// Cập nhật tiêu đề, mô tả, ảnh chia sẻ và dữ liệu có cấu trúc Article cho Google
watch([article, locale], ([item]) => {
  if (!item) return
  // Thêm khoảng trắng ở ranh giới thẻ khối để chữ không bị dính khi bỏ HTML
  const spaced = articleSummary.value.replace(/<\/?(p|div|br|li|h[1-6])\b[^>]*>/gi, ' ')
  const description = DOMPurify.sanitize(spaced, { ALLOWED_TAGS: [], ALLOWED_ATTR: [] })
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 300)
  const image = item.imageUrl ? imageUrl(item.imageUrl) : null
  const seoTitle = localizedText(locale.value, {
    vi: item.seoTitle, en: item.seoTitleEn, zh: item.seoTitleZh
  })
  const seoDescription = localizedText(locale.value, {
    vi: item.seoDescription, en: item.seoDescriptionEn,
    zh: item.seoDescriptionZh
  })
  setPageSeo({
    title: seoTitle || articleTitle.value,
    description: seoDescription || description || undefined,
    image
  })
  setStructuredData('page', {
    '@context': 'https://schema.org',
    // Dùng NewsArticle cho cả tin sự kiện: schema Event bắt buộc có ngày diễn ra và địa điểm
    '@type': 'NewsArticle',
    headline: articleTitle.value,
    description: description || undefined,
    image: image ? [absoluteUrl(image)] : undefined,
    datePublished: item.publishedAt || undefined
  })
})

const articleBody = computed(() => {
  const cleanHtml = DOMPurify.sanitize(articleContent.value)
  const parsedContent = new DOMParser().parseFromString(cleanHtml, 'text/html')
  const groups: TocGroupItem[] = []
  const idCounts = new Map<string, number>()
  let noteNumber = 0
  let currentH2Group: TocGroupItem | null = null

  const createId = (value: string) => {
    const baseId = value
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .replace(/đ/gi, 'd')
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-|-$/g, '') || 'muc-noi-dung'
    const count = (idCounts.get(baseId) || 0) + 1
    idCounts.set(baseId, count)
    return count === 1 ? baseId : `${baseId}-${count}`
  }

  parsedContent.querySelectorAll('h2, h3, p, blockquote, li').forEach((element) => {
    const tagName = element.tagName.toLowerCase()

    if (tagName === 'h2') {
      const title = element.textContent?.trim() || ''
      if (!title) return
      const id = createId(title)
      element.id = id
      const group: TocGroupItem = { id, title, kind: 'heading', children: [] }
      groups.push(group)
      currentH2Group = group
      return
    }

    if (tagName === 'h3') {
      const title = element.textContent?.trim() || ''
      if (!title) return
      const id = createId(title)
      element.id = id

      if (!currentH2Group) {
        const fallbackGroup: TocGroupItem = {
          id: createId(`phan-${groups.length + 1}`),
          title: articleTitle.value || 'Nội dung',
          kind: 'heading',
          children: []
        }
        groups.push(fallbackGroup)
        currentH2Group = fallbackGroup
      }

      currentH2Group.children.push({ id, title })
      return
    }

    if (
      (tagName === 'li' && element.querySelector('p, blockquote')) ||
      (tagName === 'p' && element.closest('blockquote'))
    ) return
    const text = element.textContent?.trim() || ''
    if (!/^(?:lưu ý|chú ý|note|important)(?:\s*[:：.!-]|\s|$)/i.test(text)) return

    noteNumber += 1
    const id = createId(`luu-y-${noteNumber}`)
    element.id = id
    element.classList.add('article-note-target')
    groups.push({
      id,
      title: noteNumber === 1 ? 'Lưu ý' : `Lưu ý ${noteNumber}`,
      kind: 'note',
      children: []
    })
  })

  return { html: parsedContent.body.innerHTML, groups }
})

function scrollToTarget(targetId: string) {
  const escapedId = typeof CSS !== 'undefined' && typeof CSS.escape === 'function'
    ? CSS.escape(targetId)
    : targetId
  const targetElement = document.querySelector(`.article-body #${escapedId}`) as HTMLElement | null
  if (!targetElement) return

  document.querySelectorAll('.article-body .toc-scroll-highlight').forEach((el) => {
    el.classList.remove('toc-scroll-highlight')
  })

  targetElement.scrollIntoView({
    behavior: 'smooth',
    block: 'center',
    inline: 'nearest'
  })

  targetElement.classList.add('toc-scroll-highlight')
  if (highlightTimeout !== null) {
    window.clearTimeout(highlightTimeout)
  }
  highlightTimeout = window.setTimeout(() => {
    targetElement.classList.remove('toc-scroll-highlight')
  }, 1200)
}

function syncRecommendedPosts(allPosts: RecentNews[]) {
  const currentType = article.value?.eventType
  recommendedPosts.value = allPosts
    .filter((item) => item.slug !== route.params.slug && (!currentType || item.eventType === currentType))
    .slice(0, 4)
}

function isGroupOpen(groupId: string) {
  return openGroups.value[groupId] ?? true
}

function toggleGroup(groupId: string) {
  openGroups.value = {
    ...openGroups.value,
    [groupId]: !isGroupOpen(groupId)
  }
}

async function loadArticle() {
  articleController?.abort()
  const controller = new AbortController()
  articleController = controller

  const slug = route.params.slug
  if (typeof slug !== 'string' || !slug) {
    article.value = null
    errorMessage.value = 'Không tìm thấy bài viết.'
    loading.value = false
    return
  }

  loading.value = true
  errorMessage.value = ''
  try {
    article.value = await getNewsArticle<NewsArticle>(slug, controller.signal)
  } catch (error) {
    if (error instanceof DOMException && error.name === 'AbortError') return
    article.value = null
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải bài viết lúc này.'
  } finally {
    if (articleController === controller) loading.value = false
  }
}

async function loadRecentPosts() {
  recentController?.abort()
  const controller = new AbortController()
  recentController = controller

  recentLoading.value = true
  recentErrorMessage.value = ''
  try {
    // Bài mới nhất của mọi loại nội dung (backend đã sắp theo ngày đăng)
    const result = await getNewsPage<PageResult<RecentNews>>(
      new URLSearchParams({ page: '0', size: '12' }),
      controller.signal
    )
    const sorted = [...result.content].sort((left, right) =>
      new Date(right.publishedAt || 0).getTime() - new Date(left.publishedAt || 0).getTime()
    )

    recentPosts.value = sorted
      .filter((item) => item.slug !== route.params.slug)
      .slice(0, 4)

    syncRecommendedPosts(sorted)
  } catch (error) {
    if (error instanceof DOMException && error.name === 'AbortError') return
    recentPosts.value = []
    recommendedPosts.value = []
    recentErrorMessage.value = error instanceof Error
      ? error.message
      : 'Không thể tải danh sách bài viết gần đây.'
  } finally {
    if (recentController === controller) recentLoading.value = false
  }
}

function imageUrl(path?: string) {
  if (!path) return newsFallbackImage
  if (/^(https?:)?\/\//i.test(path) || path.startsWith('data:')) return path
  return getNewsImageUrl(path)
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
      locale.value === 'vi' ? 'vi-VN' : locale.value === 'zh' ? 'zh-CN' : 'en-US',
      { day: '2-digit', month: 'long', year: 'numeric' }
    ).format(date)
}

onMounted(() => {
  void loadNewsContentTypes().catch(() => undefined)
  void loadArticle()
  void loadRecentPosts()
})

watch(
  () => route.params.slug,
  () => {
    openGroups.value = {}
    void loadArticle()
    void loadRecentPosts()
  }
)

watch(
  () => article.value?.eventType,
  () => {
    if (recentPosts.value.length) {
      syncRecommendedPosts(recentPosts.value)
    }
  }
)

onUnmounted(() => {
  articleController?.abort()
  recentController?.abort()
  if (highlightTimeout !== null) {
    window.clearTimeout(highlightTimeout)
  }
})
</script>

<template>
  <main class="news-article-page">
    <div v-if="loading" class="article-message" role="status">{{ t('news.loading') }}</div>
    <section v-else-if="errorMessage" class="article-message article-error" role="alert">
      <h1>{{ t('news.unavailable') }}</h1>
      <p>{{ errorMessage }}</p>
      <RouterLink to="/home/blog">{{ t('news.back') }}</RouterLink>
    </section>

    <template v-else-if="article">
      <div class="hero-banner">
        <img :src="imageUrl(article.imageUrl)" :alt="articleTitle" @error="useFallbackImage">
      </div>

      <div class="container main-layout">
        <article class="article-content">
          <div class="article-meta">
            <span class="category-badge">{{ newsTypeLabel(article.eventType) }}</span>
            <span class="publish-date">{{ t('news.updated') }} {{ formatDate(article.publishedAt) }}</span>
          </div>

          <h1 class="article-title">{{ articleTitle }}</h1>
          <div v-if="article.summary" class="lead-text" v-html="safeSummary"></div>
          <div class="article-body" v-html="articleBody.html"></div>
          <footer class="article-footer">
            <span></span>
            <RouterLink to="/home/blog">{{ t('news.more') }} <span aria-hidden="true">↗</span></RouterLink>
          </footer>
        </article>

        <aside class="article-sidebar" :aria-label="t('news.contents')">
          <section v-if="articleBody.groups.length" class="sidebar-card l-sidebar_toc">
            <div class="sidebar-header">
              <h2>{{ t('news.contents') }}</h2>
            </div>
            <nav :aria-label="t('news.contents')">
              <ul class="toc-list">
                <li
                  v-for="group in articleBody.groups"
                  :key="group.id"
                  class="toc-group"
                  :class="{ 'toc-item-note': group.kind === 'note' }"
                >
                  <div class="toc-h2-row">
                    <a
                      :href="`#${group.id}`"
                      class="toc-h2-link"
                      :class="{ 'toc-link-note': group.kind === 'note' }"
                      @click.prevent="scrollToTarget(group.id)"
                    >
                      <span>{{ group.title }}</span>
                    </a>
                    <button
                      v-if="group.children.length"
                      type="button"
                      class="toc-toggle-btn"
                      :aria-expanded="isGroupOpen(group.id)"
                      :aria-label="`Mục con của ${group.title}`"
                      @click="toggleGroup(group.id)"
                    >
                      <span class="toc-chevron" :class="{ 'is-open': isGroupOpen(group.id) }">▾</span>
                    </button>
                  </div>

                  <ul v-if="group.children.length && isGroupOpen(group.id)" class="toc-h3-list">
                    <li v-for="sub in group.children" :key="sub.id" class="toc-h3-item">
                      <a
                        :href="`#${sub.id}`"
                        class="toc-h3-link"
                        @click.prevent="scrollToTarget(sub.id)"
                      >
                        <span>{{ sub.title }}</span>
                      </a>
                    </li>
                  </ul>
                </li>
              </ul>
            </nav>
          </section>

          <section class="sidebar-card">
            <div class="sidebar-header">
              <h2>{{ t('news.recent') }}</h2>
            </div>
            <p v-if="recentLoading" class="sidebar-state" role="status">{{ t('news.loading') }}</p>
            <p v-else-if="recentErrorMessage" class="sidebar-state sidebar-error" role="alert">{{ recentErrorMessage }}
            </p>
            <p v-else-if="!recentPosts.length" class="sidebar-state">{{ t('news.none') }}</p>
            <ul v-else class="recent-list">
              <li v-for="post in recentPosts" :key="post.id">
                <RouterLink :to="articleRoute(post)">
                  <span>{{ newsTypeLabel(post.eventType) }}</span>
                  {{ recommendedTitle(post) }}
                </RouterLink>
              </li>
            </ul>
          </section>
        </aside>
      </div>

      <section class="container recommended-bottom-section">
        <div class="sidebar-card recommended-by-category">
          <div class="recommended-header">
            <h3>{{ t('news.recommended', 'Bài viết đề xuất') }}</h3>
            <span class="recommended-category-tag">{{ newsTypeLabel(article.eventType) }}</span>
          </div>

          <p v-if="recentLoading" class="sidebar-state" role="status">{{ t('news.loading') }}</p>
          <p v-else-if="!recommendedPosts.length" class="sidebar-state">{{ t('news.none') }}</p>
          <ul v-else class="recommended-grid">
            <li v-for="post in recommendedPosts" :key="`rec-${post.id}`" class="recommended-item">
              <article class="recommended-card">
                <RouterLink :to="articleRoute(post)" class="recommended-card-image">
                  <img
                    :src="imageUrl(post.imageUrl)"
                    :alt="recommendedTitle(post)"
                    loading="lazy"
                    @error="useFallbackImage"
                  />
                  <span class="recommended-card-category">{{ newsTypeLabel(post.eventType) }}</span>
                </RouterLink>

                <div class="recommended-card-body">
                  <p v-if="post.publishedAt" class="recommended-card-date">
                    <i class="bi bi-calendar3"></i>
                    <span>{{ formatDate(post.publishedAt) }}</span>
                  </p>
                  <h3>
                    <RouterLink :to="articleRoute(post)">{{ recommendedTitle(post) }}</RouterLink>
                  </h3>
                  <p v-if="recommendedSummary(post)" class="recommended-card-summary">
                    {{ recommendedSummary(post) }}
                  </p>
                  <RouterLink class="recommended-read-more" :to="articleRoute(post)">
                    <span>{{ t('news.readArticle') }}</span>
                    <span class="arrow" aria-hidden="true">→</span>
                  </RouterLink>
                </div>
              </article>
            </li>
          </ul>
        </div>
      </section>
    </template>
  </main>
</template>

<style scoped>
.news-article-page {
  min-height: 70vh;
  background: #fff;
  color: #1e293b;
  line-height: 1.7;
}

/* Khung theo tỉ lệ 1920 x 1080 (16:9), thu nhỏ còn tối đa 960px */
.hero-banner {
  width: min(1440px, calc(100% - 40px));
  aspect-ratio: 16 / 9;
  margin: 32px auto 0;
  overflow: hidden;
  border-radius: 28px;
  border: 1px solid #cce3d3;
  background: #eef3ec;
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.08);
}

.hero-banner img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.container {
  width: min(1180px, calc(100% - 40px));
  margin: 0 auto;
  padding: 40px 0 80px;
}

.main-layout {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 340px;
  gap: 48px;
  align-items: start;
  padding-bottom: 32px;
}

.article-content {
  min-width: 0;
  text-align: left;
  color: #334155;
  font-size: 15px;
  line-height: 1.85;
}

.article-meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: flex-start;
  gap: 14px;
  margin-bottom: 16px;
}

.category-badge {
  padding: 4px 12px;
  border-radius: 6px;
  background: #eef7ea;
  color: #08733c;
  font-size: 11px;
  font-weight: 800;
  letter-spacing: .04em;
}

.publish-date {
  color: #778579;
  font-size: 13px;
}

.article-title {
  margin: 0 0 18px;
  color: #19332a;
  font-size: clamp(1.8rem, 3.8vw, 2.5rem);
  font-weight: 800;
  line-height: 1.25;
  letter-spacing: -.025em;
}

.lead-text {
  margin: 0 0 24px;
  color: #526458;
  font-size: 17px;
  font-weight: 500;
  line-height: 1.75;
}

.article-body {
  color: #394b42;
}

.article-body :deep(p) {
  margin: 0 0 1.25em;
}

.article-body :deep(h2) {
  margin: 36px 0 14px;
  color: #19332a;
  font-size: 22px;
  font-weight: 700;
  line-height: 1.35;
}

.article-body :deep(h3) {
  margin: 28px 0 12px;
  color: #19332a;
  font-size: 18px;
  font-weight: 700;
  line-height: 1.4;
}

.article-body :deep(.toc-scroll-highlight) {
  border-radius: 35px;
  background: rgba(140, 197, 64, 0.2);
  box-shadow: 0 0 0 6px rgba(140, 197, 64, 0.2);
  transition: background-color 0.35s ease, box-shadow 0.35s ease;
}

.article-body :deep(.article-note-target) {
  margin: 20px 0;
  padding: 13px 16px;
  border-left: 3px solid #d5a342;
  border-radius: 0 8px 8px 0;
  background: #fff9eb;
  color: #665632;
}

.article-body :deep(ul),
.article-body :deep(ol) {
  display: grid;
  gap: 8px;
  margin: 0 0 1.25em;
  padding-left: 1.5em;
}

.article-body :deep(img) {
  display: block;
  max-width: 100%;
  height: auto;
  margin: 24px auto 8px;
  border-radius: 14px;
}

.article-body :deep(figure) {
  display: flex;
  flex-direction: column;
  align-items: center;
  margin: 24px auto;
  text-align: center;
}

.article-body :deep(figure img) {
  margin: 0 auto 8px;
}

.article-body :deep(figcaption),
.article-body :deep(.image-caption) {
  display: block;
  width: 100%;
  text-align: center;
}

.article-body :deep(a) {
  color: #08733c;
  text-decoration: underline;
}

.article-body :deep(blockquote) {
  margin: 22px 0;
  padding: 10px 18px;
  border-left: 3px solid #8cc540;
  color: #607066;
  background: #f7faf4;
}

.article-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 18px;
  margin-top: 34px;
  padding-top: 22px;
  font-size: 13px;
}

.article-footer a {
  color: #08733c;
  font-weight: 700;
  text-decoration: none;
}

.article-sidebar {
  position: sticky;
  top: 112px;
  display: flex;
  flex-direction: column;
  gap: 4px;
  max-height: calc(100vh - 136px);
  overflow-y: auto;
  padding: 8px;
  border-radius: 28px;
  background: rgba(140, 197, 64, 0.3);
  border: 1px solid #cce3d3;
  box-shadow: 0 18px 40px rgba(5, 115, 59, 0.08);
  scrollbar-width: thin;
}

.sidebar-card {
  padding: 20px;
}

.sidebar-header h2 {
  margin: 0 0 14px;
  padding-bottom: 12px;
  font-size: 13px;
  font-weight: 800;
  letter-spacing: .04em;
}

.toc-list,
.recent-list {
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin: 0;
  padding: 0;
  list-style: none;
}

.toc-group {
  display: flex;
  flex-direction: column;
}

.toc-h2-row {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 6px;
}

.toc-h2-link {
  flex: 1;
  min-width: 0;
  color: #19332a;
  font-size: 12.5px;
  font-weight: 700;
  line-height: 1.5;
  text-decoration: none;
}

.toc-h2-link:hover {
  color: #08733c;
}

.toc-toggle-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 22px;
  height: 22px;
  padding: 0;
  border: 0;
  border-radius: 6px;
  background: transparent;
  color: #53645a;
  cursor: pointer;
  flex-shrink: 0;
}

.toc-toggle-btn:hover {
  background: #eef7ea;
  color: #08733c;
}

.toc-chevron {
  display: inline-block;
  font-size: 12px;
  line-height: 1;
  transform: rotate(-90deg);
  transition: transform 0.2s ease;
}

.toc-chevron.is-open {
  transform: rotate(0deg);
}

.toc-h3-list {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin: 6px 0 4px 12px;
  padding: 0 0 0 10px;
  border-left: 1px solid #e2e8e2;
  list-style: none;
}

.toc-h3-link {
  display: block;
  color: #53645a;
  font-size: 12px;
  font-weight: 400;
  line-height: 1.5;
  text-decoration: none;
}

.toc-h3-link:hover {
  color: #08733c;
}

.toc-item-note .toc-h2-link,
.toc-link-note {
  color: #a56d13;
}

.recent-list a {
  display: block;
  color: #53645a;
  font-size: 12px;
  line-height: 1.55;
  text-decoration: none;
}

.recent-list a:hover {
  color: #08733c;
}

.recent-list a span {
  display: block;
  margin-bottom: 3px;
  color: #789647;
  font-size: 9px;
  font-weight: 800;
  letter-spacing: .08em;
}

.recommended-bottom-section {
  padding-top: 0;
  padding-bottom: 80px;
}

.recommended-by-category {
  margin-top: 0;
  padding: 24px;
}

.recommended-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  margin-bottom: 16px;
  padding-bottom: 12px;
}

.recommended-header h3 {
  margin: 0;
  color: #19332a;
  font-size: 14px;
  font-weight: 800;
  letter-spacing: .04em;
  text-transform: uppercase;
}

.recommended-category-tag {
  padding: 3px 10px;
  border-radius: 999px;
  background: #eef7ea;
  color: #08733c;
  font-size: 10px;
  font-weight: 800;
  letter-spacing: .06em;
  text-transform: uppercase;
  flex-shrink: 0;
}

.recommended-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 22px;
  margin: 0;
  padding: 0;
  list-style: none;
}

.recommended-item {
  min-width: 0;
}

.recommended-card {
  display: flex;
  flex-direction: column;
  height: 100%;
  overflow: hidden;
  border: 1px solid #e3ece1;
  border-radius: 20px;
  background: #fff;
  box-shadow: 0 4px 16px rgba(24, 50, 38, 0.04);
  transition: transform 0.3s ease, box-shadow 0.3s ease, border-color 0.3s ease;
}

.recommended-card:hover {
  transform: translateY(-6px);
  border-color: #b7d996;
  box-shadow: 0 20px 44px rgba(5, 115, 59, 0.12);
}

.recommended-card-image {
  position: relative;
  display: block;
  aspect-ratio: 16 / 10;
  overflow: hidden;
  background: #eef3ec;
}

.recommended-card-image img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.7s ease;
}

.recommended-card:hover .recommended-card-image img {
  transform: scale(1.06);
}

.recommended-card-category {
  position: absolute;
  top: 14px;
  left: 14px;
  padding: 6px 12px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.96);
  color: #05733b;
  font-size: 0.7rem;
  font-weight: 800;
  letter-spacing: 0.04em;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.recommended-card-body {
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: 22px 24px 24px;
}

.recommended-card-date {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin: 0 0 12px;
  color: #77897f;
  font-size: 0.78rem;
  font-weight: 600;
}

.recommended-card-date i {
  color: #8cc540;
}

.recommended-card h3 {
  margin: 0 0 12px;
  font-size: 1.15rem;
  font-weight: 800;
  letter-spacing: -0.015em;
  line-height: 1.36;
}

.recommended-card h3 a {
  display: -webkit-box;
  overflow: hidden;
  color: #10281d;
  text-decoration: none;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  transition: color 0.2s ease;
}

.recommended-card h3 a:hover {
  color: #05733b;
}

.recommended-card-summary {
  display: -webkit-box;
  overflow: hidden;
  margin: 0 0 18px;
  color: #5b6e63;
  font-size: 0.9rem;
  line-height: 1.65;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
}

.recommended-read-more {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  margin-top: auto;
  color: #05733b;
  font-size: 0.86rem;
  font-weight: 800;
  text-decoration: none;
}

.recommended-read-more .arrow {
  transition: transform 0.2s ease;
}

.recommended-read-more:hover .arrow {
  transform: translateX(4px);
}

.sidebar-state {
  margin: 0;
  color: #7d8b81;
  font-size: 12px;
  line-height: 1.6;
}

.sidebar-error {
  color: #a5342b;
}

.article-message {
  width: min(720px, calc(100% - 36px));
  margin: 90px auto;
  color: #65756c;
  text-align: center;
}

.article-error h1 {
  color: #19332a;
}

.article-error a {
  color: #08733c;
  font-weight: 700;
}

@media (max-width: 960px) {
  .main-layout {
    grid-template-columns: 1fr;
    gap: 32px;
  }

  .article-sidebar {
    position: static;
    max-height: none;
    overflow: visible;
  }
}

@media (max-width: 1024px) {
  .recommended-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 960px) {
  .hero-banner {
    width: calc(100% - 32px);
    margin-top: 20px;
    border-radius: 20px;
  }

  .container {
    width: calc(100% - 32px);
    padding: 26px 0 56px;
  }

  .recommended-grid {
    grid-template-columns: 1fr;
  }

  .recommended-bottom-section {
    padding-bottom: 56px;
  }

  .article-title {
    font-size: 26px;
  }

  .lead-text {
    font-size: 15px;
  }

  .article-footer {
    align-items: flex-start;
    flex-direction: column;
  }
}
</style>