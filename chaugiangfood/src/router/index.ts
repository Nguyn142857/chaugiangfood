import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import HomeView from '../components/views/HomeViews.vue'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    name: 'home',
    component: HomeView
  },
  {
    path: '/about',
    name: 'about',
    component: () => import('../components/views/AboutView.vue')
  },
  {
    path: '/products',
    name: 'products',
    component: () => import('../components/views/ProductsView.vue')
  },
  {
    path: '/products2',
    name: 'products2',
    component: () => import('../components/views/ProductsView2.vue')
  },
  {
    path: '/products/:slug',
    name: 'product-detail',
    component: () => import('../components/views/ProductDetailView.vue')
  },
  {
    path: '/products2/:slug',
    name: 'product-detail2',
    component: () => import('../components/views/ProductDetailView2.vue')
  },
  {
    path: '/certificate',
    name: 'certificate',
    component: () => import('../components/views/Certificate.vue')
  },
  {
    path: '/news',
    name: 'news',
    component: () => import('../components/views/NewsView.vue')
  },
  {
    path: '/contact',
    name: 'contact',
    component: () => import('../components/views/ContactView.vue')
  }
  , {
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