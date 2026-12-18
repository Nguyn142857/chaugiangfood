// Cập nhật <title>, meta description, Open Graph, canonical, hreflang và JSON-LD theo trang và ngôn ngữ.
import { watch } from 'vue'
import type { RouteLocationNormalizedLoaded, Router } from 'vue-router'
import i18n, { defaultLanguage, htmlLang, languageCodes, ogLocale, urlLang, type LanguageCode } from '../i18n'
import { seoContent, siteName } from './content'

// Đặt VITE_SITE_URL=https://chaugiangfood.com khi build production để canonical/hreflang luôn trỏ đúng domain
const siteUrl = (import.meta.env.VITE_SITE_URL || window.location.origin).replace(/\/$/, '')
const defaultImage = '/og-image.jpg'

export interface PageSeo {
  title?: string
  description?: string
  image?: string | null
}

let currentRoute: RouteLocationNormalizedLoaded | null = null
let pageSeo: PageSeo | null = null

function currentLanguage(): LanguageCode {
  return i18n.global.locale.value as LanguageCode
}

export function absoluteUrl(pathOrUrl: string) {
  if (/^https?:\/\//i.test(pathOrUrl)) return pathOrUrl
  return `${siteUrl}${pathOrUrl.startsWith('/') ? '' : '/'}${pathOrUrl}`
}

function languageUrl(path: string, lang: LanguageCode) {
  return lang === defaultLanguage ? absoluteUrl(path) : `${absoluteUrl(path)}?lang=${urlLang[lang]}`
}

function setMeta(attribute: 'name' | 'property', key: string, content: string) {
  let element = document.head.querySelector<HTMLMetaElement>(`meta[${attribute}="${key}"]`)
  if (!element) {
    element = document.createElement('meta')
    element.setAttribute(attribute, key)
    document.head.appendChild(element)
  }
  element.content = content
}

function setCanonical(href: string) {
  let element = document.head.querySelector<HTMLLinkElement>('link[rel="canonical"]')
  if (!element) {
    element = document.createElement('link')
    element.rel = 'canonical'
    document.head.appendChild(element)
  }
  element.href = href
}

function setAlternates(path: string | null) {
  document.head.querySelectorAll('link[rel="alternate"][hreflang]').forEach((element) => element.remove())
  if (!path) return
  const entries: [string, string][] = languageCodes.map((lang) => [htmlLang[lang], languageUrl(path, lang)])
  entries.push(['x-default', absoluteUrl(path)])
  for (const [hreflang, href] of entries) {
    const element = document.createElement('link')
    element.rel = 'alternate'
    element.hreflang = hreflang
    element.href = href
    document.head.appendChild(element)
  }
}

/** Thêm/xóa một khối JSON-LD (dữ liệu có cấu trúc) theo id. Truyền null để xóa. */
export function setStructuredData(id: string, data: object | null) {
  const selector = `script[type="application/ld+json"][data-seo="${id}"]`
  document.head.querySelector(selector)?.remove()
  if (!data) return
  const element = document.createElement('script')
  element.type = 'application/ld+json'
  element.dataset.seo = id
  element.textContent = JSON.stringify(data)
  document.head.appendChild(element)
}

/** Gọi từ trang có dữ liệu động (chi tiết sản phẩm, bài viết) sau khi tải xong. */
export function setPageSeo(seo: PageSeo) {
  pageSeo = seo
  render()
}

function render() {
  const route = currentRoute
  if (!route) return
  const lang = currentLanguage()
  // Trang danh mục dùng nội dung SEO mặc định của trang sản phẩm (tiêu đề được ghi đè bằng setPageSeo)
  const routeName = route.name === 'products-category' ? 'products' : String(route.name || '')
  const isAdmin = route.path.startsWith('/admin')
  const table = seoContent[lang]
  const base = table[routeName] || table.home!

  const title = pageSeo?.title || base.title
  const fullTitle = routeName === 'home' && !pageSeo?.title ? title : `${title} | ${siteName[lang]}`
  const description = (pageSeo?.description || base.description).replace(/\s+/g, ' ').trim().slice(0, 300)
  const noindex = isAdmin || Boolean(route.meta.noindex)
  const canonical = languageUrl(route.path, lang)

  document.title = isAdmin ? `Admin | ${siteName[lang]}` : fullTitle
  document.documentElement.lang = htmlLang[lang]
  setMeta('name', 'description', description)
  setMeta('name', 'robots', noindex ? 'noindex, nofollow' : 'index, follow')
  setMeta('property', 'og:type', routeName === 'product-detail' || routeName === 'news-detail' ? 'article' : 'website')
  setMeta('property', 'og:site_name', siteName[lang])
  setMeta('property', 'og:title', fullTitle)
  setMeta('property', 'og:description', description)
  setMeta('property', 'og:url', canonical)
  setMeta('property', 'og:image', absoluteUrl(pageSeo?.image || defaultImage))
  setMeta('property', 'og:locale', ogLocale[lang])
  setMeta('name', 'twitter:card', 'summary_large_image')
  setCanonical(canonical)
  setAlternates(noindex ? null : route.path)
}

export function setupSeo(router: Router) {
  router.beforeEach((to, from) => {
    if (to.path !== from.path) {
      pageSeo = null
      setStructuredData('page', null)
    }
  })
  router.afterEach((to) => {
    currentRoute = to
    render()
  })

  watch(i18n.global.locale, (lang) => {
    render()
    // Nếu URL đang có ?lang= thì cập nhật theo ngôn ngữ mới để tải lại trang vẫn đúng ngôn ngữ
    const route = router.currentRoute.value
    if (route.query.lang !== undefined) {
      const code = lang as LanguageCode
      const query = { ...route.query }
      if (code === defaultLanguage) delete query.lang
      else query.lang = urlLang[code]
      void router.replace({ query })
    }
  })
}
