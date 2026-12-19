import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import HomeView from '../features/home/views/HomeView.vue'
import { PRODUCT_LIST_ROUTE_NAMES } from '../features/products/utils/categoryRoute'

const ProductsView = () => import('../features/products/views/ProductsView.vue')
const isProductListRoute = (name: unknown) =>
  (PRODUCT_LIST_ROUTE_NAMES as readonly unknown[]).includes(name)

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    name: 'home',
    component: HomeView
  },
  {
    path: '/catalog',
    name: 'catalog',
    meta: {
      breadcrumb: 'CATALOG',
      breadcrumbParents: [{ label: 'ABOUT US', to: '/about' }]
    },
    component: () => import('../features/about/views/CatalogCG.vue')
  },
  {
    path: '/about',
    name: 'about',
    meta: { breadcrumb: 'ABOUT US' },
    component: () => import('../features/about/views/AboutView.vue')
  },
  {
    path: '/who-we-are',
    name: 'who-we-are',
    meta: {
      breadcrumb: 'WHO WE ARE',
      breadcrumbParents: [{ label: 'ABOUT US', to: '/about' }]
    },
    component: () => import('../features/about/views/WhoWeAreView.vue')
  },
  {
    path: '/our-factory',
    name: 'our-factory',
    meta: {
      breadcrumb: 'OUR FACTORY',
      breadcrumbParents: [{ label: 'ABOUT US', to: '/about' }]
    },
    component: () => import('../features/about/views/OurFactoryView.vue')
  },
  {
    path: '/company-profile',
    name: 'company-profile',
    meta: {
      breadcrumb: 'COMPANY PROFILE',
      breadcrumbParents: [{ label: 'ABOUT US', to: '/about' }]
    },
    component: () => import('../features/about/views/CompanyProfileView.vue')
  },
  {
    path: '/products',
    name: 'products',
    meta: { breadcrumb: 'PRODUCTS', breadcrumbSection: true },
    component: ProductsView
  },
  // Danh sách sản phẩm lọc theo danh mục, ví dụ /products/category/coconut-drink
  {
    path: '/products/category/:categorySlug',
    name: 'products-category',
    meta: { breadcrumb: 'PRODUCTS', breadcrumbSection: true },
    component: ProductsView
  },
  {
    path: '/products/:slug',
    name: 'product-detail',
    meta: {
      breadcrumb: 'PRODUCT',
      breadcrumbParents: [{ label: 'PRODUCTS', to: '/products' }]
    },
    component: () => import('../features/products/views/ProductDetailView.vue')
  },
  // Giữ đường dẫn cũ /products2 để link đã chia sẻ không bị hỏng
  {
    path: '/products2',
    redirect: (to) => ({ path: '/products', query: to.query })
  },
  {
    path: '/products2/:slug',
    redirect: (to) => ({ name: 'product-detail', params: { slug: to.params.slug } })
  },
  {
    path: '/certificate',
    name: 'certificate',
    meta: { breadcrumb: 'CERTIFICATES' },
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
    meta: {
      breadcrumb: 'BEVERAGE PRODUCTS DEVELOPMENT',
      breadcrumbParents: [{ label: 'SERVICES', to: '/services' }]
    },
    component: () => import('../features/Services/views/ServiceBeverageProducts.vue')
  },
  {
    path: '/service/beverage-packaging-design',
    name: 'beverage-packaging-design',
    meta: {
      breadcrumb: 'BEVERAGE PACKAGING DESIGN',
      breadcrumbParents: [{ label: 'SERVICES', to: '/services' }]
    },
    component: () => import('../features/Services/views/ServicepPackingDesigner.vue')
  },
  {
    path: '/service/beverage-private-label',
    name: 'beverage-private-label',
    meta: {
      breadcrumb: 'BEVERAGE PRIVATE LABEL',
      breadcrumbParents: [{ label: 'SERVICES', to: '/services' }]
    },
    component: () => import('../features/Services/views/ServicePrivateLabel.vue')
  },
  {
    path: '/home/blog/:category/:slug',
    name: 'news-detail',
    meta: {
      breadcrumb: 'NEWS DETAILS',
      breadcrumbParents: [{ label: 'NEWS & EVENTS', to: '/home/blog' }]
    },
    component: () => import('../features/news/views/NewsDetailView.vue')
  },
  {
    path: '/home/blog/:category?',
    name: 'blog',
    meta: { breadcrumb: 'BLOG', breadcrumbSection: true },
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
    meta: {
      breadcrumb: 'NEWS DETAILS',
      breadcrumbParents: [{ label: 'NEWS & EVENTS', to: '/home/blog' }]
    },
    component: () => import('../features/news/views/NewsDetailView.vue')
  },
  {
    path: '/contact',
    name: 'contact',
    meta: { breadcrumb: 'CONTACT US' },
    component: () => import('../features/contact/views/ContactView.vue')
  },
  {
    path: '/recruitment',
    name: 'recruitment',
    meta: { breadcrumb: 'RECRUITMENT' },
    component: () => import('../features/recruitment/views/RecruitmentView.vue')
  },
  {
    path: '/admin',
    redirect: '/admin/dashboard'
  },
  {
    path: '/admin/dashboard',
    name: 'admin-dashboard',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/product',
    name: 'admin-products',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/news',
    name: 'admin-news',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    // Trang tạo / sửa bài viết: /admin/news/new hoặc /admin/news/{slug}
    path: '/admin/news/:slug',
    name: 'admin-news-editor',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/news-categories',
    name: 'admin-news-categories',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/recruitments',
    name: 'admin-recruitments',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/applications',
    name: 'admin-applications',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/contacts',
    name: 'admin-contacts',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/certifications',
    name: 'admin-certifications',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/packaging-types',
    name: 'admin-packaging-types',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/production-models',
    name: 'admin-production-models',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/shelf-life-options',
    name: 'admin-shelf-life-options',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/news-content-types',
    name: 'admin-news-content-types',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/packaging-kinds',
    name: 'admin-packaging-kinds',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/packaging-materials',
    name: 'admin-packaging-materials',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/packaging-styles',
    name: 'admin-packaging-styles',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/admin/catelogyproduct',
    name: 'admin-catelogy-product',
    component: () => import('../features/admin/views/AdminView.vue')
  },
  {
    path: '/:pathMatch(.*)*',
    name: 'not-found',
    meta: { breadcrumb: '404', noindex: true },
    component: () => import('../features/common/NotFoundView.vue')
  }
]

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) return savedPosition
    // Đổi danh mục / tìm kiếm trong trang sản phẩm: giữ nguyên vị trí cuộn
    if (isProductListRoute(to.name) && isProductListRoute(from.name)) return false
    return { top: 0 }
  }
})

export default router