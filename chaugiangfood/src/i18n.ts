import { createI18n } from 'vue-i18n'
import vi from './locales/vi'
import en from './locales/en'
import cn from './locales/cn'
import sa from './locales/sa'

export type LanguageCode = 'vi' | 'en' | 'cn' | 'sa'

export const languageCodes: LanguageCode[] = ['vi', 'en', 'cn', 'sa']
export const defaultLanguage: LanguageCode = 'en'

// Mã chuẩn BCP 47 dùng cho <html lang>, hreflang và og:locale
export const htmlLang: Record<LanguageCode, string> = { vi: 'vi', en: 'en', cn: 'zh-CN', sa: 'ar' }
export const ogLocale: Record<LanguageCode, string> = { vi: 'vi_VN', en: 'en_US', cn: 'zh_CN', sa: 'ar_AR' }
// Giá trị tham số ?lang= trên URL (dùng mã chuẩn để Google hiểu đúng)
export const urlLang: Record<LanguageCode, string> = { vi: 'vi', en: 'en', cn: 'zh', sa: 'ar' }

export function parseLanguage(value: string | null | undefined): LanguageCode | null {
  if (!value) return null
  const code = value.toLowerCase()
  if (code === 'zh' || code === 'zh-cn') return 'cn'
  if (code === 'ar') return 'sa'
  return languageCodes.includes(code as LanguageCode) ? (code as LanguageCode) : null
}

// Ưu tiên ?lang= trên URL (để mỗi ngôn ngữ có URL riêng cho SEO), sau đó tới lựa chọn đã lưu
const urlLanguage = parseLanguage(new URLSearchParams(window.location.search).get('lang'))
const initialLocale: LanguageCode = urlLanguage || parseLanguage(localStorage.getItem('lang')) || defaultLanguage
if (urlLanguage) localStorage.setItem('lang', urlLanguage)

export default createI18n({
  legacy: false,
  locale: initialLocale,
  fallbackLocale: 'en',
  messages: { vi, en, cn, sa }
})
