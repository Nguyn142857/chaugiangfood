import { createI18n } from 'vue-i18n'
import vi from './locales/vi'
import en from './locales/en'
import zh from './locales/zh'
import ar from './locales/ar'

export type LanguageCode = 'vi' | 'en' | 'zh' | 'ar'

export const languageCodes: LanguageCode[] = ['vi', 'en', 'zh', 'ar']
export const defaultLanguage: LanguageCode = 'en'

// Mã chuẩn BCP 47 dùng cho <html lang>, hreflang và og:locale
export const htmlLang: Record<LanguageCode, string> = { vi: 'vi', en: 'en', zh: 'zh-CN', ar: 'ar' }
export const ogLocale: Record<LanguageCode, string> = { vi: 'vi_VN', en: 'en_US', zh: 'zh_CN', ar: 'ar_AR' }
// Giá trị tham số ?lang= trên URL (dùng mã chuẩn để Google hiểu đúng)
export const urlLang: Record<LanguageCode, string> = { vi: 'vi', en: 'en', zh: 'zh', ar: 'ar' }

export function parseLanguage(value: string | null | undefined): LanguageCode | null {
  if (!value) return null
  const code = value.toLowerCase()
  if (code === 'cn' || code === 'zh' || code === 'zh-cn') return 'zh'
  if (code === 'ar') return 'ar'
  return languageCodes.includes(code as LanguageCode) ? (code as LanguageCode) : null
}

// Ưu tiên ?lang= trên URL (để mỗi ngôn ngữ có URL riêng cho SEO), sau đó tới lựa chọn đã lưu
const urlLanguage = parseLanguage(new URLSearchParams(window.location.search).get('lang'))
const storedLanguage = parseLanguage(localStorage.getItem('lang'))
const initialLocale: LanguageCode = urlLanguage || storedLanguage || defaultLanguage
if (urlLanguage) localStorage.setItem('lang', urlLanguage)
else if (storedLanguage && localStorage.getItem('lang') !== storedLanguage) {
  localStorage.setItem('lang', storedLanguage)
}

export default createI18n({
  legacy: false,
  locale: initialLocale,
  fallbackLocale: 'en',
  messages: { vi, en, zh, ar }
})
