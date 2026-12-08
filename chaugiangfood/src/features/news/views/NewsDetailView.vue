<script setup lang="ts">
import DOMPurify from 'dompurify'
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import newsFallbackImage from '../../../assets/social image - square/Bentre template_batcheditor_fotor (1).jpg'

interface NewsArticle {
  id: number
  title: string
  slug: string
  summary?: string
  content?: string
  imageUrl?: string
  eventType: 'NEWS' | 'EVENT'
  publishedAt?: string
}

interface RecentNews {
  id: number
  title: string
  slug: string
  eventType: 'NEWS' | 'EVENT'
  publishedAt?: string
}

interface PageResult<T> {
  content: T[]
}

interface ArticleHeading {
  id: string
  title: string
}

const route = useRoute()
const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const article = ref<NewsArticle | null>(null)
const recentPosts = ref<RecentNews[]>([])
const loading = ref(true)
const recentLoading = ref(true)
const errorMessage = ref('')
const recentErrorMessage = ref('')

const safeSummary = computed(() => DOMPurify.sanitize(article.value?.summary || ''))
const articleBody = computed(() => {
  const cleanHtml = DOMPurify.sanitize(article.value?.content || article.value?.summary || '')
  const parsedContent = new DOMParser().parseFromString(cleanHtml, 'text/html')
  const headings: ArticleHeading[] = []
  const idCounts = new Map<string, number>()

  parsedContent.querySelectorAll('h2, h3').forEach((heading) => {
    const title = heading.textContent?.trim() || ''
    if (!title) return

    const baseId = title
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .replace(/đ/gi, 'd')
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-|-$/g, '') || 'muc-noi-dung'
    const count = (idCounts.get(baseId) || 0) + 1
    idCounts.set(baseId, count)
    const id = count === 1 ? baseId : `${baseId}-${count}`

    heading.id = id
    headings.push({ id, title })
  })

  return { html: parsedContent.body.innerHTML, headings }
})

async function loadArticle() {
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
    const response = await fetch(`${apiBaseUrl}/api/news/${encodeURIComponent(slug)}`)
    if (response.status === 404) throw new Error('Bài viết không tồn tại hoặc đã được gỡ xuống.')
    if (!response.ok) throw new Error('Không thể tải bài viết lúc này.')
    article.value = await response.json() as NewsArticle
  } catch (error) {
    article.value = null
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải bài viết lúc này.'
  } finally {
    loading.value = false
  }
}

async function loadRecentPosts() {
  recentLoading.value = true
  recentErrorMessage.value = ''
  try {
    const [newsResponse, eventResponse] = await Promise.all([
      fetch(`${apiBaseUrl}/api/news?type=NEWS&page=0&size=6`),
      fetch(`${apiBaseUrl}/api/news?type=EVENT&page=0&size=6`)
    ])
    if (!newsResponse.ok || !eventResponse.ok) {
      throw new Error('Không thể tải danh sách bài viết gần đây.')
    }

    const [newsResult, eventResult] = await Promise.all([
      newsResponse.json() as Promise<PageResult<RecentNews>>,
      eventResponse.json() as Promise<PageResult<RecentNews>>
    ])
    recentPosts.value = [...newsResult.content, ...eventResult.content]
      .filter((item) => item.slug !== route.params.slug)
      .sort((left, right) =>
        new Date(right.publishedAt || 0).getTime() - new Date(left.publishedAt || 0).getTime()
      )
      .slice(0, 4)
  } catch (error) {
    recentPosts.value = []
    recentErrorMessage.value = error instanceof Error
      ? error.message
      : 'Không thể tải danh sách bài viết gần đây.'
  } finally {
    recentLoading.value = false
  }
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

onMounted(() => {
  void loadArticle()
  void loadRecentPosts()
})
watch(() => route.params.slug, () => {
  void loadArticle()
  void loadRecentPosts()
})
</script>

<template>
  <main class="news-article-page">
    <div v-if="loading" class="article-message" role="status">Đang tải bài viết...</div>
    <section v-else-if="errorMessage" class="article-message article-error" role="alert">
      <h1>Không thể mở bài viết</h1>
      <p>{{ errorMessage }}</p>
      <RouterLink to="/news">Quay lại trang tin tức</RouterLink>
    </section>

    <template v-else-if="article">
      <div class="hero-banner">
        <img :src="imageUrl(article.imageUrl)" :alt="article.title" @error="useFallbackImage">
      </div>

      <div class="container main-layout">
        <article class="article-content">
          <RouterLink to="/news" class="article-back"><span aria-hidden="true">←</span> Tất cả bài viết</RouterLink>
          <div class="article-meta">
            <span class="category-badge">{{ article.eventType === 'EVENT' ? 'SỰ KIỆN' : 'TIN TỨC' }}</span>
            <span class="publish-date">Cập nhật ngày {{ formatDate(article.publishedAt) }}</span>
          </div>

          <h1 class="article-title">{{ article.title }}</h1>
          <div v-if="article.summary" class="lead-text" v-html="safeSummary"></div>
          <div class="article-body" v-html="articleBody.html"></div>
          <footer class="article-footer">
            <span>Chia sẻ hành trình cùng Châu Giang Food</span>
            <RouterLink to="/news">Khám phá thêm bài viết <span aria-hidden="true">↗</span></RouterLink>
          </footer>
        </article>

        <aside class="article-sidebar" aria-label="Thông tin bài viết">
          <section v-if="articleBody.headings.length" class="sidebar-card">
            <div class="sidebar-header"><h2>NỘI DUNG BÀI VIẾT</h2></div>
            <nav aria-label="Mục lục bài viết">
              <ul class="toc-list">
                <li v-for="item in articleBody.headings" :key="item.id">
                  <a :href="`#${item.id}`">{{ item.title }}</a>
                </li>
              </ul>
            </nav>
          </section>

          <section class="sidebar-card">
            <div class="sidebar-header"><h2>BÀI VIẾT GẦN ĐÂY</h2></div>
            <p v-if="recentLoading" class="sidebar-state" role="status">Đang tải bài viết...</p>
            <p v-else-if="recentErrorMessage" class="sidebar-state sidebar-error" role="alert">{{ recentErrorMessage }}</p>
            <p v-else-if="!recentPosts.length" class="sidebar-state">Chưa có bài viết khác.</p>
            <ul v-else class="recent-list">
              <li v-for="post in recentPosts" :key="post.id">
                <RouterLink :to="{ name: 'news-detail', params: { slug: post.slug } }">
                  <span>{{ post.eventType === 'EVENT' ? 'SỰ KIỆN' : 'TIN TỨC' }}</span>
                  {{ post.title }}
                </RouterLink>
              </li>
            </ul>
          </section>
        </aside>
      </div>
    </template>
  </main>
</template>

<style scoped>
.news-article-page { min-height: 70vh; background: #fff; color: #1e293b; line-height: 1.7; }
.hero-banner { width: 100%; max-height: 440px; overflow: hidden; background: #f1f5f9; }
.hero-banner img { display: block; width: 100%; height: 440px; object-fit: cover; }
.container { width: min(1180px, calc(100% - 40px)); margin: 0 auto; padding: 40px 0 80px; }
.main-layout { display: grid; grid-template-columns: minmax(0, 1fr) 340px; gap: 48px; align-items: start; }
.article-content { min-width: 0; color: #334155; font-size: 15px; line-height: 1.85; }
.article-back { display: inline-flex; align-items: center; gap: 9px; margin-bottom: 25px; color: #08733c; font-size: 13px; font-weight: 700; text-decoration: none; }
.article-back:hover { color: #075b36; }
.article-meta { display: flex; align-items: center; gap: 14px; margin-bottom: 16px; }
.category-badge { padding: 4px 12px; border-radius: 6px; background: #eef7ea; color: #08733c; font-size: 11px; font-weight: 800; letter-spacing: .04em; }
.publish-date { color: #778579; font-size: 13px; }
.article-title { margin: 0 0 18px; color: #19332a; font-size: clamp(1.8rem, 3.8vw, 2.5rem); font-weight: 800; line-height: 1.25; letter-spacing: -.025em; }
.lead-text { margin: 0 0 24px; color: #526458; font-size: 17px; font-weight: 500; line-height: 1.75; }
.article-body { color: #394b42; }
.article-body :deep(p) { margin: 0 0 1.25em; }
.article-body :deep(h2) { margin: 36px 0 14px; color: #19332a; font-size: 22px; font-weight: 700; line-height: 1.35; scroll-margin-top: 24px; }
.article-body :deep(h3) { margin: 28px 0 12px; color: #19332a; font-size: 18px; font-weight: 700; line-height: 1.4; scroll-margin-top: 24px; }
.article-body :deep(ul), .article-body :deep(ol) { display: grid; gap: 8px; margin: 0 0 1.25em; padding-left: 1.5em; }
.article-body :deep(img) { display: block; max-width: 100%; height: auto; margin: 24px auto; border-radius: 12px; }
.article-body :deep(a) { color: #08733c; text-decoration: underline; }
.article-body :deep(pre) { overflow-x: auto; padding: 14px; border-radius: 9px; background: #f1f5f2; font-size: .9em; }
.article-body :deep(blockquote) { margin: 22px 0; padding: 10px 18px; border-left: 3px solid #8cc540; color: #607066; background: #f7faf4; }
.article-footer { display: flex; align-items: center; justify-content: space-between; gap: 18px; margin-top: 34px; padding-top: 22px; border-top: 1px solid #e2e8e2; color: #748078; font-size: 13px; }
.article-footer a { color: #08733c; font-weight: 700; text-decoration: none; }
.article-sidebar { position: sticky; top: 24px; display: flex; flex-direction: column; gap: 22px; }
.sidebar-card { padding: 20px; border: 1px solid #e2e8e2; border-radius: 12px; background: #fff; box-shadow: 0 4px 16px #173a2508; }
.sidebar-header h2 { margin: 0 0 14px; padding-bottom: 12px; border-bottom: 1px solid #e8eee8; color: #19332a; font-size: 13px; font-weight: 800; letter-spacing: .04em; }
.toc-list, .recent-list { display: flex; flex-direction: column; gap: 11px; margin: 0; padding: 0; list-style: none; }
.toc-list li + li { padding-left: 10px; border-left: 1px solid #dfe8df; }
.toc-list a, .recent-list a { display: block; color: #53645a; font-size: 12px; line-height: 1.55; text-decoration: none; }
.toc-list a:hover, .recent-list a:hover { color: #08733c; }
.recent-list a span { display: block; margin-bottom: 3px; color: #789647; font-size: 9px; font-weight: 800; letter-spacing: .08em; }
.sidebar-state { margin: 0; color: #7d8b81; font-size: 12px; line-height: 1.6; }
.sidebar-error { color: #a5342b; }
.article-message { width: min(720px, calc(100% - 36px)); margin: 90px auto; color: #65756c; text-align: center; }
.article-error h1 { color: #19332a; }
.article-error a { color: #08733c; font-weight: 700; }
@media (max-width: 960px) { .main-layout { grid-template-columns: 1fr; gap: 32px; } .article-sidebar { position: static; } }
@media (max-width: 600px) {
  .hero-banner img { height: 280px; }
  .container { width: calc(100% - 32px); padding: 26px 0 56px; }
  .article-title { font-size: 26px; }
  .lead-text { font-size: 15px; }
  .article-footer { align-items: flex-start; flex-direction: column; }
}
</style>
