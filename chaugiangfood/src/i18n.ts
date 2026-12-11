import { createI18n } from 'vue-i18n'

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
  messages: {
    vi: {
      nav: {
        home: 'TRANG CHỦ',
        about: 'GIỚI THIỆU',
        products: 'SẢN PHẨM',
        certificate: 'CHỨNG NHẬN',
        services: 'dịch vụ',
        news: 'TIN TỨC',
        contact: 'LIÊN HỆ',
        recruitment: 'TUYỂN DỤNG'
      },
      search: {
        placeholder: 'Tìm kiếm sản phẩm...',
        label: 'Tìm kiếm sản phẩm',
        submit: 'Thực hiện tìm kiếm'
      }
    },
    en: {
      nav: {
        home: 'HOME',
        about: 'ABOUT US',
        products: 'PRODUCTS',
        certificate: 'CERTIFICATES',
        services: 'SERVICES',
        news: 'NEWS',
        contact: 'CONTACT US',
        recruitment: 'RECRUITMENT'
      },
      search: {
        placeholder: 'Search products...',
        label: 'Search products',
        submit: 'Submit search'
      }
    },
    cn: {
      nav: {
        home: '首页',
        about: '关于我们',
        products: '产品',
        certificate: '证书',
        news: '新闻',
        contact: '联系我们',
        recruitment: '招聘'
      },
      search: {
        placeholder: '搜索产品...',
        label: '搜索产品',
        submit: '提交搜索'
      }
    }
  }
})
