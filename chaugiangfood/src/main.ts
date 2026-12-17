import { createApp } from 'vue'
import './style.css'
import App from './App.vue'
import router from './router'
import i18n from './i18n'
import { setupRevealAnimations } from './utils/revealAnimations'
import { setupSeo } from './seo/seo'

const app = createApp(App)
app.use(i18n)
app.use(router)
setupSeo(router)
app.mount('#app')

setupRevealAnimations()