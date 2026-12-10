import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import HomeView from '../features/home/views/HomeView.vue'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    name: 'home',
    component: HomeView
  },
  {
    path: '/about',
    name: 'about',
    component: () => import('../features/about/views/AboutView.vue')
  }, 
  {
    path: '/footer',
    name: 'footer',
    component: () => import('../components/layout/Footer.vue')
  }, 
  {
    path: '/our-story',
    name: 'our-story',
    component: () => import('../features/about/views/OurStoryView.vue')
  },
  {
    path: '/our-factory',
    name: 'our-factory',
    component: () => import('../features/about/views/OurFactoryView.vue')
  },
  {
    path: '/company-profile',
    name: 'company-profile',
    component: () => import('../features/about/views/CompanyProfileView.vue')
  },
  // {
  //   path: '/products',
  //   name: 'products',
  //   component: () => import('../features/products/views/ProductsView.vue')
  // },
  {
    path: '/products',
    name: 'products',
    component: () => import('../features/products/views/ProductsView2.vue')
  },
  {
    path: '/products/:slug',
    name: 'product-detail',
    component: () => import('../features/products/views/ProductDetailView.vue')
  },
  {
    path: '/products2/:slug',
    name: 'product-detail2',
    component: () => import('../features/products/views/ProductDetailView2.vue')
  },
  {
    path: '/certificate',
    name: 'certificate',
    component: () => import('../features/certificates/views/CertificateView.vue')
  },
  {
    path: '/home/blog/:category/:slug',
    name: 'news-detail',
    component: () => import('../features/news/views/NewsDetailView.vue')
  },
  {
    path: '/home/blog/:category?',
    name: 'blog',
    component: () => import('../features/news/views/NewsView.vue')
  },
  {
    path: '/home/news/:category?',
    redirect: (to) => ({ name: 'blog', params: to.params.category ? { category: to.params.category } : {} })
  },
  {
    path: '/news',
    redirect: { name: 'blog' }
  },
  {
    path: '/news/:slug',
    name: 'legacy-news-detail',
    component: () => import('../features/news/views/NewsDetailView.vue')
  },
  {
    path: '/contact',
    name: 'contact',
    component: () => import('../features/contact/views/ContactView.vue')
  },
  {
    path: '/recruitment',
    name: 'recruitment',
    component: () => import('../features/recruitment/views/RecruitmentView.vue')
  },
  {
    path: '/admin',
    name: 'admin',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/aaaa',
    name: 'aaaa',
    component: () => import('../features/news/views/aaaaaaaa.vue')
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/'
  }
]

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
  scrollBehavior() {
    return { top: 0 }
  }
})

export default router