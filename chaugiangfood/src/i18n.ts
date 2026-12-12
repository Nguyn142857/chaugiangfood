import { createI18n } from 'vue-i18n'
import vi from './locales/vi'
import en from './locales/en'
import cn from './locales/cn'

type LanguageCode = 'vi' | 'en' | 'cn'

const languageCodes: LanguageCode[] = ['vi', 'en', 'cn']
const storedLanguage = localStorage.getItem('lang')
const initialLocale: LanguageCode =
  storedLanguage && languageCodes.includes(storedLanguage as LanguageCode)
    ? storedLanguage as LanguageCode
    : 'vi'

export default createI18n({
  legacy: false,
  locale: initialLocale,
  fallbackLocale: 'vi',
  messages: { vi, en, cn }
})
