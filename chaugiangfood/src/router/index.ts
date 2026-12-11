import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import HomeView from '../features/home/views/HomeView2.vue'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    name: 'home',
    component: HomeView
  },
  // {
  //   path: '/home2',
  //   name: 'home2',
  //   component: () => import('../features/home/views/HomeView2.vue')
  // },
  {
    path: '/catalog',
    name: 'catalog',
    component: () => import('../features/about/views/CatalogCG.vue')
  },
  {
    path: '/about',
    name: 'about',
    component: () => import('../features/about/views/AboutView.vue')
  },
  {
    path: '/who-we-are',
    name: 'who-we-are',
    component: () => import('../features/about/views/WhoWeAreView.vue')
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
  {
    path: '/products',
    name: 'products',
    component: () => import('../features/products/views/ProductsView2.vue')
  },
  {
    path: '/products2',
    name: 'products2',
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
  // Redirect /services về trang dịch vụ chính để breadcrumb không bị văng về Home
  {
    path: '/services',
    redirect: '/service/beverage-products-development'
  },
  {
    path: '/service/beverage-products-development',
    name: 'beverage-products-development',
    component: () => import('../features/Services/views/ServiceBeverageProducts.vue')
  },
  {
    path: '/service/beverage-packaging-design',
    name: 'beverage-packaging-design',
    component: () => import('../features/Services/views/ServicepPackingDesigner.vue')
  },
  {
    path: '/service/beverage-private-label',
    name: 'beverage-private-label',
    component: () => import('../features/Services/views/ServicePrivateLabel.vue')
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