<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AdminApplicationDetailModal from '../applications/AdminApplicationDetailModal.vue'
import AdminCvPreviewModal from '../applications/AdminCvPreviewModal.vue'
import AdminApplicationsPage from '../applications/AdminApplicationsPage.vue'
import AdminCategoryEditorModal from '../categories/AdminCategoryEditorModal.vue'
import AdminCategoriesPage from '../categories/AdminCategoriesPage.vue'
import AdminContactDetailModal from '../contacts/AdminContactDetailModal.vue'
import AdminContactsPage from '../contacts/AdminContactsPage.vue'
import AdminArticleEditorModal from '../news/AdminArticleEditorModal.vue'
import AdminNewsPage from '../news/AdminNewsPage.vue'
import AdminOverviewPage from '../overview/AdminOverviewPage.vue'
import AdminProductEditorModal from '../products/AdminProductEditorModal.vue'
import AdminProductsPage from '../products/AdminProductsPage.vue'
import AdminRecruitmentEditorModal from '../recruitments/AdminRecruitmentEditorModal.vue'
import AdminRecruitmentsPage from '../recruitments/AdminRecruitmentsPage.vue'
import BackgoundImage from '../../../assets/social image - square/aboutushome2.jpg'
import CGlogo from '../../../assets/logo.png'
import type {
  Applicant,
  AdminCategory,
  Article,
  ApplicationStatus,
  Contact,
  ContactStatus,
  NewsStatus,
  Product,
  ProductCategoryOption,
  ProductStatus,
  Recruitment,
  RecruitmentStatus,
  Report,
  Section
} from '../shared/types'
import type {
  ApplicationReviewForm,
  ArticleEditorForm,
  CategoryEditorForm,
  ContactReviewForm,
  ProductEditorForm,
  ProductCategoryEditorForm,
  RecruitmentEditorForm
} from '../shared/form-types'
import '../shared/admin-pages.css'

interface PageResult<T> {
  content: T[]
  totalElements: number
  totalPages: number
}

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const route = useRoute()
const router = useRouter()
const PAGE_SIZE = 10
const RECRUITMENT_LOOKUP_PAGE_SIZE = 100
const ADMIN_TOKEN_KEY = 'cgf-admin-token'
const ADMIN_TOKEN_EXPIRES_AT_KEY = 'cgf-admin-token-expires-at'
const SIX_DAYS_SECONDS = 6 * 24 * 60 * 60

function readStoredToken() {
  const storedToken = localStorage.getItem(ADMIN_TOKEN_KEY) || ''
  if (!storedToken) return ''

  const expiresAtRaw = localStorage.getItem(ADMIN_TOKEN_EXPIRES_AT_KEY)
  const expiresAt = expiresAtRaw ? Number(expiresAtRaw) : NaN
  if (!Number.isFinite(expiresAt) || Date.now() >= expiresAt) {
    localStorage.removeItem(ADMIN_TOKEN_KEY)
    localStorage.removeItem(ADMIN_TOKEN_EXPIRES_AT_KEY)
    return ''
  }
  return storedToken
}

const token = ref(readStoredToken())
const email = ref('')
const password = ref('')
const loginPending = ref(false)
const loading = ref(false)
const errorMessage = ref('')
const successMessage = ref('')
const activeSection = ref<Section>('overview')
const currentPage = ref(0)
const totalPages = ref(0)
const totalElements = ref(0)

const report = ref<Report | null>(null)
const products = ref<Product[]>([])
const productCategoryOptions = ref<ProductCategoryOption[]>([])
const productCategoryFilter = ref<number | null>(null)
const articles = ref<Article[]>([])
const productCategories = ref<AdminCategory[]>([])
const newsCategories = ref<AdminCategory[]>([])
const recruitments = ref<Recruitment[]>([])
const applicants = ref<Applicant[]>([])
const contacts = ref<Contact[]>([])

const sectionLabels: Record<Section, string> = {
  overview: 'Tổng quan',
  products: 'Sản phẩm',
  'product-categories': 'Danh mục sản phẩm',
  news: 'Bài viết',
  'news-categories': 'Danh mục bài viết',
  recruitments: 'Tuyển dụng',
  applications: 'Hồ sơ ứng tuyển',
  contacts: 'Phản hồi khách hàng'
}
const sections: Section[] = [
  'overview', 'products', 'product-categories', 'news', 'news-categories',
  'recruitments', 'applications', 'contacts'
]

const productForm = reactive<ProductEditorForm>({
  id: 0,
  sku: '',
  name: '',
  nameEn: '',
  slug: '',
  shortDescription: '',
  shortDescriptionEn: '',
  description: '',
  descriptionEn: '',
  manufacturer: '',
  rawMaterials: '',
  rawMaterialsEn: '',
  volume: '',
  packingSpecification: '',
  safetyCertificate: '',
  placeOfOrigin: '',
  shelfLife: '',
  salesLocations: '',
  sellingPoints: '',
  sellingPointsEn: '',
  paymentTerms: '',
  moq: '',
  thumbnailUrl: '',
  additionalImageUrls: [],
  isFeatured: false,
  status: 'DRAFT' as ProductStatus,
  categories: []
})

const articleForm = reactive<ArticleEditorForm>({
  id: 0,
  title: '',
  titleEn: '',
  slug: '',
  summary: '',
  summaryEn: '',
  content: '',
  contentEn: '',
  imageUrl: '',
  videoUrl: '',
  newsCategoryId: '',
  eventType: 'NEWS' as 'NEWS' | 'EVENT',
  status: 'DRAFT' as NewsStatus,
  featured: false
})

const categoryForm = reactive<CategoryEditorForm>({
  id: 0,
  name: '',
  nameEn: '',
  slug: '',
  description: '',
  descriptionEn: '',
  imageUrl: '',
  sortOrder: '0',
  active: true
})

const recruitmentForm = reactive<RecruitmentEditorForm>({
  id: 0,
  positionCode: '',
  positionName: '',
  positionNameEn: '',
  department: '',
  location: '',
  employmentType: 'FULL_TIME' as Recruitment['employmentType'],
  quantity: '1',
  requirements: '',
  requirementsEn: '',
  benefits: '',
  benefitsEn: '',
  salaryMin: '',
  salaryMax: '',
  deadline: '',
  status: 'DRAFT' as RecruitmentStatus
})

const applicationForm = reactive<ApplicationReviewForm>({
  id: 0,
  status: 'NEW' as ApplicationStatus,
  internalNote: ''
})

const contactForm = reactive<ContactReviewForm>({
  id: 0,
  status: 'UNANSWERED' as ContactStatus,
  responseNote: ''
})

const editor = ref<'product' | 'article' | 'category' | 'recruitment' | null>(null)
const categoryEditorKind = ref<'product' | 'news'>('product')
const selectedApplicant = ref<Applicant | null>(null)
const selectedRecruitment = computed(() =>
  recruitments.value.find((item) => item.id === selectedApplicant.value?.recruitmentId) || null
)
const selectedContact = ref<Contact | null>(null)
const cvPreviewOpen = ref(false)
const cvPreviewLoading = ref(false)
const cvPreviewError = ref('')
const cvPreviewUrl = ref('')
const cvPreviewFormat = ref<'pdf' | 'word' | null>(null)
const cvPreviewApplicant = ref<Applicant | null>(null)
const categoryImageUploading = ref(false)
let cvPreviewObjectUrl = ''
let cvPreviewController: AbortController | null = null

function resolveAdminImageUrl(url: string | null | undefined) {
  if (!url) return undefined
  if (/^https?:\/\//i.test(url)) return url
  const normalizedUrl = url.startsWith('uploads/') ? `/${url}` : url
  return normalizedUrl.startsWith('/uploads/') ? `${apiBaseUrl}${normalizedUrl}` : normalizedUrl
}

const maxMonthlyActivity = computed(() =>
  Math.max(1, ...(report.value?.monthlyActivity.map(
    (item) => item.applications + item.contacts
  ) || []))
)

async function request<T>(path: string, init: RequestInit = {}): Promise<T> {
  const headers = new Headers(init.headers)
  if (token.value) headers.set('Authorization', `Bearer ${token.value}`)
  if (init.body && !(init.body instanceof FormData)) headers.set('Content-Type', 'application/json')
  const response = await fetch(`${apiBaseUrl}${path}`, { ...init, headers })

  if (response.status === 401) {
    logout()
    throw new Error('Phiên đăng nhập không hợp lệ hoặc đã hết hạn. Vui lòng đăng nhập lại.')
  }
  if (response.status === 403) {
    throw new Error('Tài khoản đã đăng nhập nhưng chưa được cấp quyền quản trị. Hãy đăng xuất và dùng tài khoản có role ADMIN hoặc SUPER_ADMIN.')
  }
  if (!response.ok) {
    const body = await response.text()
    let message = body || `Yêu cầu thất bại (${response.status})`
    try {
      const parsed = JSON.parse(body) as { detail?: string; message?: string; error?: string }
      message = parsed.detail || parsed.message || parsed.error || message
    } catch {
      // Use the server response text when it is not JSON.
    }
    throw new Error(message)
  }
  if (response.status === 204) return undefined as T
  return response.json() as Promise<T>
}

async function uploadAdminImage(file: File, folder: 'news' | 'products' | 'categories') {
  if (!file.type.startsWith('image/')) {
    errorMessage.value = 'Vui lòng chọn một tập tin ảnh.'
    return
  }
  if (file.size > 10 * 1024 * 1024) {
    errorMessage.value = 'Kích thước ảnh không được vượt quá 10 MB.'
    return
  }

  const payload = new FormData()
  payload.append('file', file)
  payload.append('folder', folder)
  if (folder === 'categories') categoryImageUploading.value = true
  try {
    const result = await request<{ url: string }>('/api/admin/uploads', {
      method: 'POST',
      body: payload
    })
    if (folder === 'news') articleForm.imageUrl = result.url
    if (folder === 'products') productForm.thumbnailUrl = result.url
    if (folder === 'categories') categoryForm.imageUrl = result.url
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải ảnh lên.'
  } finally {
    if (folder === 'categories') categoryImageUploading.value = false
  }
}

async function uploadAdditionalProductImages(files: File[]) {
  for (const file of files) {
    if (!file.type.startsWith('image/') || file.size > 10 * 1024 * 1024) {
      errorMessage.value = 'Ảnh phụ phải là tập tin ảnh dung lượng không vượt quá 10 MB.'
      continue
    }
    const payload = new FormData()
    payload.append('file', file)
    payload.append('folder', 'products')
    try {
      const result = await request<{ url: string }>('/api/admin/uploads', {
        method: 'POST',
        body: payload
      })
      if (!productForm.thumbnailUrl) {
        productForm.thumbnailUrl = result.url
        continue
      }
      productForm.additionalImageUrls.push(result.url)
    } catch (error) {
      errorMessage.value = error instanceof Error ? error.message : 'Không thể tải ảnh phụ lên.'
    }
  }
}

async function login() {
  errorMessage.value = ''
  loginPending.value = true
  try {
    const response = await fetch(`${apiBaseUrl}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: email.value.trim(), password: password.value })
    })
    if (!response.ok) throw new Error('Email hoặc mật khẩu không chính xác.')
    const result = await response.json() as { accessToken: string; expiresIn?: number }
    const expiresInSeconds = typeof result.expiresIn === 'number' && result.expiresIn > 0
      ? result.expiresIn
      : SIX_DAYS_SECONDS
    token.value = result.accessToken
    localStorage.setItem(ADMIN_TOKEN_KEY, token.value)
    localStorage.setItem(ADMIN_TOKEN_EXPIRES_AT_KEY, String(Date.now() + expiresInSeconds * 1000))
    password.value = ''
    if (route.path === '/admin/dashboard') {
      await loadSection('overview')
    } else if (route.path === '/admin/catelogyproduct') {
      await loadSection('product-categories')
    } else if (route.path === '/admin/news') {
      await loadSection('news')
    } else {
      await loadSection('products')
    }
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể đăng nhập.'
  } finally {
    loginPending.value = false
  }
}

function logout() {
  token.value = ''
  localStorage.removeItem(ADMIN_TOKEN_KEY)
  localStorage.removeItem(ADMIN_TOKEN_EXPIRES_AT_KEY)
  sessionStorage.removeItem(ADMIN_TOKEN_KEY)
  activeSection.value = 'overview'
  report.value = null
}

async function loadSection(section: Section, page = 0) {
  activeSection.value = section
  const sectionRoutes: Record<Section, string> = {
    overview: '/admin/dashboard',
    products: '/admin/product',
    'product-categories': '/admin/catelogyproduct',
    news: '/admin/news',
    'news-categories': '/admin/news-categories',
    recruitments: '/admin/recruitments',
    applications: '/admin/applications',
    contacts: '/admin/contacts'
  }
  if (route.path !== sectionRoutes[section]) {
    void router.replace(sectionRoutes[section])
  }
  currentPage.value = page
  errorMessage.value = ''
  successMessage.value = ''
  loading.value = true
  try {
    if (section === 'overview') {
      report.value = await request<Report>('/api/admin/reports')
    } else if (section === 'products') {
      await loadProductCategoryOptions()
      const params = new URLSearchParams({ page: String(page), size: String(PAGE_SIZE) })
      if (productCategoryFilter.value !== null) {
        params.set('categoryId', String(productCategoryFilter.value))
      }
      const result = await request<PageResult<Product>>(`/api/products?${params}`)
      products.value = result.content.map((item) => ({
        ...item,
        thumbnailUrl: resolveAdminImageUrl(
          item.thumbnailUrl || item.additionalImageUrls?.[0]
        ),
        additionalImageUrls: (item.additionalImageUrls || [])
          .map((url) => resolveAdminImageUrl(url))
          .filter((url): url is string => Boolean(url))
      }))
      totalPages.value = result.totalPages
      totalElements.value = result.totalElements
    } else if (section === 'product-categories') {
      productCategories.value = await request<AdminCategory[]>('/api/admin/product-categories')
      totalElements.value = productCategories.value.length
    } else if (section === 'news') {
      newsCategories.value = await request<AdminCategory[]>('/api/admin/news-categories')
      const result = await request<PageResult<Article>>(`/api/admin/news?page=${page}&size=${PAGE_SIZE}`)
      articles.value = result.content
      totalPages.value = result.totalPages
      totalElements.value = result.totalElements
    } else if (section === 'news-categories') {
      newsCategories.value = await request<AdminCategory[]>('/api/admin/news-categories')
      totalElements.value = newsCategories.value.length
    } else if (section === 'recruitments') {
      const result = await request<PageResult<Recruitment>>(`/api/admin/recruitments?page=${page}&size=${PAGE_SIZE}`)
      recruitments.value = result.content
      totalPages.value = result.totalPages
      totalElements.value = result.totalElements
    } else if (section === 'applications') {
      const [result, firstRecruitmentPage] = await Promise.all([
        request<PageResult<Applicant>>(`/api/admin/applications?page=${page}&size=${PAGE_SIZE}`),
        request<PageResult<Recruitment>>(`/api/admin/recruitments?page=0&size=${RECRUITMENT_LOOKUP_PAGE_SIZE}`)
      ])
      const remainingRecruitmentPages = await Promise.all(
        Array.from({ length: Math.max(0, firstRecruitmentPage.totalPages - 1) }, (_, index) =>
          request<PageResult<Recruitment>>(`/api/admin/recruitments?page=${index + 1}&size=${RECRUITMENT_LOOKUP_PAGE_SIZE}`)
        )
      )
      applicants.value = result.content
      recruitments.value = [
        ...firstRecruitmentPage.content,
        ...remainingRecruitmentPages.flatMap((recruitmentPage) => recruitmentPage.content)
      ]
      totalPages.value = result.totalPages
      totalElements.value = result.totalElements
    } else {
      const result = await request<PageResult<Contact>>(`/api/admin/contacts?page=${page}&size=${PAGE_SIZE}`)
      contacts.value = result.content
      totalPages.value = result.totalPages
      totalElements.value = result.totalElements
    }
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải dữ liệu.'
  } finally {
    loading.value = false
  }
}

function filterProductsByCategory(categoryId: number | null) {
  if (productCategoryFilter.value === categoryId) return
  productCategoryFilter.value = categoryId
  void loadSection('products', 0)
}

function resetProductForm() {
  Object.assign(productForm, {
    id: 0, sku: '', name: '', nameEn: '', slug: '', shortDescription: '',
    shortDescriptionEn: '', description: '', descriptionEn: '', rawMaterials: '',
    rawMaterialsEn: '', packingSpecification: '', safetyCertificate: '',
    placeOfOrigin: '', shelfLife: '', salesLocations: '', sellingPoints: '',
    sellingPointsEn: '', paymentTerms: '', moq: '',
    manufacturer: '', volume: '', thumbnailUrl: '', additionalImageUrls: [],
    isFeatured: false, status: 'DRAFT', categories: []
  })
}

async function loadProductCategoryOptions() {
  if (productCategoryOptions.value.length) return
  productCategoryOptions.value = await request<ProductCategoryOption[]>('/api/categories')
}

async function openNewProduct() {
  resetProductForm()
  try {
    await loadProductCategoryOptions()
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải danh mục sản phẩm.'
  }
  editor.value = 'product'
}

async function editProduct(item: Product) {
  try {
    await loadProductCategoryOptions()
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải danh mục sản phẩm.'
  }
  Object.assign(productForm, {
    id: item.id, sku: item.sku, name: item.name, nameEn: item.nameEn || '',
    slug: item.slug, shortDescription: item.shortDescription || '',
    shortDescriptionEn: item.shortDescriptionEn || '',
    description: item.description || '', descriptionEn: item.descriptionEn || '',
    manufacturer: item.manufacturer || '',
    rawMaterials: item.rawMaterials || '', rawMaterialsEn: item.rawMaterialsEn || '',
    volume: item.volume || '', packingSpecification: item.packingSpecification || '',
    safetyCertificate: item.productSafetyCertificate || '', placeOfOrigin: item.placeOfOrigin || '',
    shelfLife: item.shelfLife || '', salesLocations: item.salesLocations || '',
    sellingPoints: item.sellingPoints || '', sellingPointsEn: item.sellingPointsEn || '',
    paymentTerms: item.paymentTerms || '', moq: item.moq || '',
    thumbnailUrl: item.thumbnailUrl || '',
    additionalImageUrls: item.additionalImageUrls || [],
    isFeatured: item.isFeatured, status: item.status,
    categories: (item.categories || []).map((category): ProductCategoryEditorForm => ({
      categoryId: category.categoryId,
      categoryName: category.categoryName || '',
      categoryNameEn: category.categoryNameEn || '',
      isPrimary: category.isPrimary
    }))
  })
  editor.value = 'product'
}

async function saveProduct() {
  errorMessage.value = ''
  try {
    const body = {
      sku: productForm.sku.trim(),
      name: productForm.name.trim(),
      nameEn: productForm.nameEn.trim() || null,
      slug: productForm.slug.trim(),
      shortDescription: productForm.shortDescription.trim() || null,
      shortDescriptionEn: productForm.shortDescriptionEn.trim() || null,
      description: productForm.description.trim() || null,
      descriptionEn: productForm.descriptionEn.trim() || null,
      manufacturer: productForm.manufacturer.trim() || null,
      rawMaterials: productForm.rawMaterials.trim() || null,
      rawMaterialsEn: productForm.rawMaterialsEn.trim() || null,
      volume: productForm.volume.trim() || null,
      packingSpecification: productForm.packingSpecification.trim() || null,
      safetyCertificate: productForm.safetyCertificate.trim() || null,
      placeOfOrigin: productForm.placeOfOrigin.trim() || null,
      shelfLife: productForm.shelfLife.trim() || null,
      salesLocations: productForm.salesLocations.trim() || null,
      sellingPoints: productForm.sellingPoints.trim() || null,
      sellingPointsEn: productForm.sellingPointsEn.trim() || null,
      paymentTerms: productForm.paymentTerms.trim() || null,
      moq: productForm.moq.trim() || null,
      thumbnailUrl: productForm.thumbnailUrl.trim() || null,
      additionalImageUrls: productForm.additionalImageUrls,
      isFeatured: productForm.isFeatured,
      status: productForm.status,
      categories: productForm.categories
        .filter((category) => category.categoryId !== null)
        .map((category) => ({
          categoryId: category.categoryId,
          categoryName: category.categoryName.trim() || null,
          categoryNameEn: category.categoryNameEn.trim() || null,
          isPrimary: category.isPrimary
        }))
    }
    const path = productForm.id ? `/api/products/${productForm.id}` : '/api/products'
    await request(path, { method: productForm.id ? 'PUT' : 'POST', body: JSON.stringify(body) })
    editor.value = null
    successMessage.value = 'Đã lưu sản phẩm.'
    await loadSection('products')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu sản phẩm.'
  }
}

async function deleteProduct(item: Product) {
  if (!window.confirm(`Ẩn sản phẩm "${item.name}" khỏi hệ thống?`)) return
  try {
    await request(`/api/products/${item.id}`, { method: 'DELETE' })
    successMessage.value = 'Đã chuyển sản phẩm khỏi danh sách hoạt động.'
    await loadSection('products')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa sản phẩm.'
  }
}

function resetCategoryForm() {
    Object.assign(categoryForm, {
      id: 0,
      name: '',
      nameEn: '',
      slug: '',
      description: '',
      descriptionEn: '',
      imageUrl: '',
      sortOrder: '0',
      active: true
    })
}

function openNewCategory(kind: 'product' | 'news') {
    categoryEditorKind.value = kind
    resetCategoryForm()
    editor.value = 'category'
}

function editCategory(kind: 'product' | 'news', item: AdminCategory) {
    categoryEditorKind.value = kind
    Object.assign(categoryForm, {
      id: item.id,
      name: item.name,
      nameEn: item.nameEn || '',
      slug: item.slug,
      description: item.description || '',
      descriptionEn: item.descriptionEn || '',
      imageUrl: item.imageUrl || '',
      sortOrder: String(item.sortOrder),
      active: item.active
    })
    editor.value = 'category'
}

async function saveCategory() {
    errorMessage.value = ''
    try {
      const basePath = categoryEditorKind.value === 'product'
        ? '/api/admin/product-categories'
        : '/api/admin/news-categories'
      const body = {
        name: categoryForm.name.trim(),
        nameEn: categoryForm.nameEn.trim() || null,
        slug: categoryForm.slug.trim(),
        description: categoryForm.description.trim() || null,
        descriptionEn: categoryForm.descriptionEn.trim() || null,
        imageUrl: categoryEditorKind.value === 'product'
          ? categoryForm.imageUrl.trim() || null
          : null,
        sortOrder: Number(categoryForm.sortOrder),
        active: categoryForm.active
      }
      const path = categoryForm.id ? `${basePath}/${categoryForm.id}` : basePath
      await request(path, {
        method: categoryForm.id ? 'PUT' : 'POST',
        body: JSON.stringify(body)
      })
      editor.value = null
      successMessage.value = 'Đã lưu danh mục.'
      await loadSection(categoryEditorKind.value === 'product'
        ? 'product-categories'
        : 'news-categories')
    } catch (error) {
      errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu danh mục.'
    }
}

async function deleteCategory(kind: 'product' | 'news', item: AdminCategory) {
    if (!window.confirm(`Xóa danh mục "${item.name}"?`)) return
    try {
      const basePath = kind === 'product'
        ? '/api/admin/product-categories'
        : '/api/admin/news-categories'
      await request(`${basePath}/${item.id}`, { method: 'DELETE' })
      successMessage.value = 'Đã xóa danh mục.'
      await loadSection(kind === 'product' ? 'product-categories' : 'news-categories')
    } catch (error) {
      errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa danh mục.'
  }
}

function resetArticleForm() {
  Object.assign(articleForm, {
    id: 0, title: '', titleEn: '', slug: '', summary: '', summaryEn: '', content: '',
    contentEn: '', imageUrl: '', videoUrl: '', newsCategoryId: '',
    eventType: 'NEWS', status: 'DRAFT', featured: false
  })
}

function openNewArticle() {
  resetArticleForm()
  editor.value = 'article'
}

function editArticle(item: Article) {
  Object.assign(articleForm, {
    id: item.id, title: item.title, titleEn: item.titleEn || '', slug: item.slug,
    summary: item.summary || '', summaryEn: item.summaryEn || '', content: item.content,
    contentEn: item.contentEn || '', imageUrl: item.imageUrl || '', videoUrl: item.videoUrl || '',
    newsCategoryId: item.newsCategoryId == null ? '' : String(item.newsCategoryId),
    eventType: item.eventType, status: item.status, featured: item.featured
  })
  editor.value = 'article'
}

async function saveArticle() {
  errorMessage.value = ''
  if (!articleForm.content.replace(/<[^>]*>/g, '').replace(/&nbsp;|&#160;/gi, ' ').trim()) {
    errorMessage.value = 'Vui lòng nhập nội dung bài viết.'
    return
  }

  try {
    const body = {
      title: articleForm.title.trim(),
      titleEn: articleForm.titleEn.trim() || null,
      slug: articleForm.slug.trim(),
      summary: articleForm.summary.trim() || null,
      summaryEn: articleForm.summaryEn.trim() || null,
      content: articleForm.content.trim(),
      contentEn: articleForm.contentEn.trim() || null,
      imageUrl: articleForm.imageUrl.trim() || null,
      videoUrl: articleForm.videoUrl.trim() || null,
      newsCategoryId: articleForm.newsCategoryId ? Number(articleForm.newsCategoryId) : null,
      eventType: articleForm.eventType,
      status: articleForm.status,
      featured: articleForm.featured
    }
    const path = articleForm.id ? `/api/admin/news/${articleForm.id}` : '/api/admin/news'
    await request(path, { method: articleForm.id ? 'PUT' : 'POST', body: JSON.stringify(body) })
    editor.value = null
    successMessage.value = 'Đã lưu bài viết.'
    await loadSection('news')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu bài viết.'
  }
}

async function deleteArticle(item: Article) {
  if (!window.confirm(`Lưu trữ bài viết "${item.title}"?`)) return
  try {
    await request(`/api/admin/news/${item.id}`, { method: 'DELETE' })
    successMessage.value = 'Đã lưu trữ bài viết.'
    await loadSection('news')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu trữ bài viết.'
  }
}

function resetRecruitmentForm() {
  Object.assign(recruitmentForm, {
    id: 0, positionCode: '', positionName: '', positionNameEn: '', department: '',
    location: '', employmentType: 'FULL_TIME', quantity: '1', requirements: '',
    requirementsEn: '', benefits: '', benefitsEn: '', salaryMin: '', salaryMax: '',
    deadline: '', status: 'DRAFT'
  })
}

function openNewRecruitment() {
  resetRecruitmentForm()
  editor.value = 'recruitment'
}

function editRecruitment(item: Recruitment) {
  Object.assign(recruitmentForm, {
    id: item.id, positionCode: item.positionCode, positionName: item.positionName,
    positionNameEn: item.positionNameEn || '', department: item.department || '',
    location: item.location || '', employmentType: item.employmentType,
    quantity: String(item.quantity), requirements: item.requirements,
    requirementsEn: item.requirementsEn || '', benefits: item.benefits,
    benefitsEn: item.benefitsEn || '', salaryMin: item.salaryMin == null ? '' : String(item.salaryMin),
    salaryMax: item.salaryMax == null ? '' : String(item.salaryMax),
    deadline: item.deadline || '', status: item.status
  })
  editor.value = 'recruitment'
}

async function saveRecruitment() {
  errorMessage.value = ''
  try {
    const body = {
      positionCode: recruitmentForm.positionCode.trim(),
      positionName: recruitmentForm.positionName.trim(),
      positionNameEn: recruitmentForm.positionNameEn.trim() || null,
      department: recruitmentForm.department.trim() || null,
      location: recruitmentForm.location.trim() || null,
      employmentType: recruitmentForm.employmentType,
      quantity: Number(recruitmentForm.quantity),
      requirements: recruitmentForm.requirements.trim(),
      requirementsEn: recruitmentForm.requirementsEn.trim() || null,
      benefits: recruitmentForm.benefits.trim(),
      benefitsEn: recruitmentForm.benefitsEn.trim() || null,
      salaryMin: recruitmentForm.salaryMin ? Number(recruitmentForm.salaryMin) : null,
      salaryMax: recruitmentForm.salaryMax ? Number(recruitmentForm.salaryMax) : null,
      deadline: recruitmentForm.deadline || null,
      status: recruitmentForm.status
    }
    const path = recruitmentForm.id
      ? `/api/admin/recruitments/${recruitmentForm.id}`
      : '/api/admin/recruitments'
    await request(path, {
      method: recruitmentForm.id ? 'PUT' : 'POST',
      body: JSON.stringify(body)
    })
    editor.value = null
    successMessage.value = 'Đã lưu vị trí tuyển dụng.'
    await loadSection('recruitments')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu vị trí tuyển dụng.'
  }
}

async function closeRecruitment(item: Recruitment) {
  if (!window.confirm(`Đóng vị trí "${item.positionName}"? Hồ sơ đã nhận sẽ được giữ lại.`)) return
  try {
    await request(`/api/admin/recruitments/${item.id}`, { method: 'DELETE' })
    successMessage.value = 'Đã đóng vị trí tuyển dụng.'
    await loadSection('recruitments')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể đóng vị trí.'
  }
}

function openApplicant(item: Applicant) {
  selectedApplicant.value = item
  Object.assign(applicationForm, {
    id: item.id, status: item.status, internalNote: item.internalNote || ''
  })
}

function closeApplicant() {
  selectedApplicant.value = null
}

async function saveApplicationReview() {
  if (!selectedApplicant.value) return
  try {
    await request(`/api/admin/applications/${applicationForm.id}`, {
      method: 'PATCH',
      body: JSON.stringify({ status: applicationForm.status, internalNote: applicationForm.internalNote })
    })
    closeApplicant()
    successMessage.value = 'Đã cập nhật trạng thái hồ sơ.'
    await loadSection('applications')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể cập nhật hồ sơ.'
  }
}

function openContact(item: Contact) {
  selectedContact.value = item
  Object.assign(contactForm, {
    id: item.id, status: item.status, responseNote: item.responseNote || ''
  })
}

async function saveContactReview() {
  if (!selectedContact.value) return
  try {
    await request(`/api/admin/contacts/${contactForm.id}`, {
      method: 'PATCH',
      body: JSON.stringify({ status: contactForm.status, responseNote: contactForm.responseNote })
    })
    selectedContact.value = null
    successMessage.value = 'Đã cập nhật phản hồi khách hàng.'
    await loadSection('contacts')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể cập nhật phản hồi.'
  }
}

async function downloadCv(applicant: Applicant) {
  try {
    const response = await fetch(`${apiBaseUrl}/api/admin/applications/${applicant.id}/cv`, {
      headers: { Authorization: `Bearer ${token.value}` }
    })
    if (!response.ok) throw new Error('Không tải được hồ sơ đính kèm.')
    const url = URL.createObjectURL(await response.blob())
    const link = document.createElement('a')
    link.href = url
    link.download = response.headers.get('Content-Disposition')?.match(/filename="?([^";]+)"?/i)?.[1]
      || `ho-so-ung-vien-${applicant.id}`
    link.click()
    window.setTimeout(() => URL.revokeObjectURL(url), 1000)
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không tải được hồ sơ.'
  }
}

async function previewCv(applicant: Applicant) {
  closeCvPreview()
  cvPreviewOpen.value = true
  cvPreviewLoading.value = true
  cvPreviewApplicant.value = applicant
  const controller = new AbortController()
  cvPreviewController = controller

  try {
    const response = await fetch(`${apiBaseUrl}/api/admin/applications/${applicant.id}/cv`, {
      headers: { Authorization: `Bearer ${token.value}` },
      signal: controller.signal
    })
    if (!response.ok) throw new Error('Không tải được hồ sơ đính kèm.')

    const contentType = response.headers.get('Content-Type') || ''
    const disposition = response.headers.get('Content-Disposition') || ''
    const filename = disposition.match(/filename="?([^";]+)"?/i)?.[1] || ''
    const extension = filename.split('.').pop()?.toLowerCase()
    const blob = await response.blob()
    if (controller.signal.aborted) return

    if (contentType.includes('application/pdf') || extension === 'pdf') {
      const pdfBlob = blob.type === 'application/pdf'
        ? blob
        : new Blob([blob], { type: 'application/pdf' })
      cvPreviewFormat.value = 'pdf'
      cvPreviewObjectUrl = URL.createObjectURL(pdfBlob)
      cvPreviewUrl.value = cvPreviewObjectUrl
    } else if (extension === 'doc' || extension === 'docx') {
      cvPreviewFormat.value = 'word'
    } else {
      throw new Error('Định dạng hồ sơ này chưa hỗ trợ xem trước.')
    }
  } catch (error) {
    if (!controller.signal.aborted) {
      cvPreviewError.value = error instanceof Error ? error.message : 'Không thể xem trước hồ sơ.'
    }
  } finally {
    if (!controller.signal.aborted) {
      cvPreviewLoading.value = false
      cvPreviewController = null
    }
  }
}

function closeCvPreview() {
  cvPreviewController?.abort()
  cvPreviewController = null
  cvPreviewOpen.value = false
  cvPreviewLoading.value = false
  cvPreviewError.value = ''
  cvPreviewUrl.value = ''
  cvPreviewFormat.value = null
  cvPreviewApplicant.value = null
  if (cvPreviewObjectUrl) {
    URL.revokeObjectURL(cvPreviewObjectUrl)
    cvPreviewObjectUrl = ''
  }
}

onMounted(() => {
  if (!token.value) return
  loadSectionFromRoute()
})

function sectionFromRoute(path: string): Section {
  if (path === '/admin/dashboard') return 'overview'
  if (path === '/admin/catelogyproduct') return 'product-categories'
  if (path === '/admin/news-categories') return 'news-categories'
  if (path === '/admin/news') return 'news'
  if (path === '/admin/recruitments') return 'recruitments'
  if (path === '/admin/applications') return 'applications'
  if (path === '/admin/contacts') return 'contacts'
  return 'products'
}

function loadSectionFromRoute() {
  void loadSection(sectionFromRoute(route.path))
}

watch(() => route.path, (path) => {
  if (token.value) {
    void loadSection(sectionFromRoute(path))
  }
})
onBeforeUnmount(closeCvPreview)
</script>

<template>
  <div v-if="!token" class="admin-login"
    :style="{ backgroundImage: `linear-gradient(135deg, rgba(244, 247, 245, 0.88), rgba(244, 247, 245, 0.72)), url(${BackgoundImage})` }">
    <form class="login-card" @submit.prevent="login">
      <a class="brand-mark" href="/" aria-label="Châu Giang Food"><img :src="CGlogo" alt="Châu Giang Food"></a>
      <p class="eyebrow">CHÂU GIANG FOOD</p>
      <h1>Đăng nhập quản trị</h1>
      <p class="login-copy">Đăng nhập bằng tài khoản quản trị đã được cấp.</p>
      <label for="admin-email">Email</label>
      <input id="admin-email" v-model="email" type="email" autocomplete="username" required>
      <label for="admin-password">Mật khẩu</label>
      <input id="admin-password" v-model="password" type="password" autocomplete="current-password" required>
      <p v-if="errorMessage" class="alert error" role="alert">{{ errorMessage }}</p>
      <button class="primary-button wide" type="submit" :disabled="loginPending">
        {{ loginPending ? 'Đang đăng nhập...' : 'Đăng nhập' }}
      </button>
      <a class="back-link" href="/">← Quay lại trang chủ</a>
    </form>
  </div>

  <div v-else class="admin-shell">
    <aside class="admin-sidebar">
      <a class="sidebar-brand" href="/" aria-label="Châu Giang Food">
        <span class="brand-mark small"><img :src="CGlogo" alt="Châu Giang Food"></span>
        <span><strong>CHÂU GIANG</strong><small>ADMIN CONSOLE</small></span>
      </a>
      <p class="nav-caption">QUẢN LÝ</p>
      <nav class="admin-nav" aria-label="Điều hướng quản trị">
        <button v-for="section in sections" :key="section" type="button" :class="{ active: activeSection === section }"
          @click="loadSection(section)">
          <span class="nav-dot"></span>
          {{ sectionLabels[section] }}
          <span v-if="section === 'applications' && report?.newApplications" class="nav-count">
            {{ report.newApplications }}
          </span>
          <span v-if="section === 'contacts' && report?.unansweredContacts" class="nav-count">
            {{ report.unansweredContacts }}
          </span>
        </button>
      </nav>
      <div class="sidebar-bottom">
        <a href="/" class="public-link">← Xem website</a>
        <button type="button" class="logout-button" @click="logout">Đăng xuất</button>
      </div>
    </aside>

    <main class="admin-main">
      <header class="topbar">
        <div>
          <p class="eyebrow">BẢNG ĐIỀU KHIỂN</p>
          <h1>{{ sectionLabels[activeSection] }}</h1>
        </div>
        <div class="topbar-right">
          <span class="user-chip"><span class="user-avatar">Q</span> Quản trị viên</span>
        </div>
      </header>

      <div v-if="errorMessage" class="alert error page-alert" role="alert">
        {{ errorMessage }}
        <button type="button" aria-label="Đóng thông báo" @click="errorMessage = ''">×</button>
      </div>
      <div v-if="successMessage" class="alert success page-alert" role="status">
        {{ successMessage }}
        <button type="button" aria-label="Đóng thông báo" @click="successMessage = ''">×</button>
      </div>

      <AdminOverviewPage v-if="activeSection === 'overview'" :report="report" :loading="loading"
        :max-monthly-activity="maxMonthlyActivity" @refresh="loadSection('overview')" />
      <AdminProductsPage v-else-if="activeSection === 'products'" :items="products"
        :category-options="productCategoryOptions" :selected-category-id="productCategoryFilter" :loading="loading"
        :total-elements="totalElements" :current-page="currentPage" :total-pages="totalPages" @add="openNewProduct"
        @edit="editProduct" @delete="deleteProduct" @refresh="loadSection('products')"
        @page-change="loadSection('products', $event)" @category-change="filterProductsByCategory" />
      <AdminCategoriesPage v-else-if="activeSection === 'product-categories'"
        :items="productCategories" kind="product" :loading="loading"
        @add="openNewCategory('product')" @edit="editCategory('product', $event)"
        @delete="deleteCategory('product', $event)" @refresh="loadSection('product-categories')" />
      <AdminNewsPage v-else-if="activeSection === 'news'" :items="articles" :loading="loading"
        :total-elements="totalElements" :current-page="currentPage" :total-pages="totalPages" @add="openNewArticle"
        @edit="editArticle" @archive="deleteArticle" @refresh="loadSection('news')"
        @page-change="loadSection('news', $event)" />
      <AdminCategoriesPage v-else-if="activeSection === 'news-categories'"
        :items="newsCategories" kind="news" :loading="loading"
        @add="openNewCategory('news')" @edit="editCategory('news', $event)"
        @delete="deleteCategory('news', $event)" @refresh="loadSection('news-categories')" />
      <AdminRecruitmentsPage v-else-if="activeSection === 'recruitments'" :items="recruitments" :loading="loading"
        :total-elements="totalElements" :current-page="currentPage" :total-pages="totalPages" @add="openNewRecruitment"
        @edit="editRecruitment" @close="closeRecruitment" @refresh="loadSection('recruitments')"
        @page-change="loadSection('recruitments', $event)" />
      <AdminApplicationsPage v-else-if="activeSection === 'applications'" :items="applicants" :loading="loading"
        :current-page="currentPage" :total-pages="totalPages" @open="openApplicant" @download-cv="downloadCv"
        @refresh="loadSection('applications')" @page-change="loadSection('applications', $event)" />
      <AdminContactsPage v-else :items="contacts" :loading="loading" :current-page="currentPage"
        :total-pages="totalPages" @open="openContact" @refresh="loadSection('contacts')"
        @page-change="loadSection('contacts', $event)" />
    </main>

    <AdminProductEditorModal v-if="editor === 'product'" v-model:form="productForm"
      :category-options="productCategoryOptions" @close="editor = null" @save="saveProduct"
      @upload-image="uploadAdminImage($event, 'products')"
      @upload-additional-images="uploadAdditionalProductImages" />
    <AdminArticleEditorModal v-else-if="editor === 'article'" v-model:form="articleForm"
      :category-options="newsCategories" @close="editor = null" @save="saveArticle"
      @upload-image="uploadAdminImage($event, 'news')" />
    <AdminCategoryEditorModal v-else-if="editor === 'category'" :form="categoryForm"
      :kind="categoryEditorKind" :image-uploading="categoryImageUploading"
      @close="editor = null" @save="saveCategory"
      @upload-image="uploadAdminImage($event, 'categories')" />
    <AdminRecruitmentEditorModal v-else-if="editor === 'recruitment'" v-model:form="recruitmentForm"
      @close="editor = null" @save="saveRecruitment" />

    <AdminApplicationDetailModal v-if="selectedApplicant" v-model:form="applicationForm" :applicant="selectedApplicant"
      :recruitment="selectedRecruitment" @close="closeApplicant" @download-cv="downloadCv" @preview-cv="previewCv"
      @save="saveApplicationReview" />
    <AdminCvPreviewModal v-if="cvPreviewOpen" :loading="cvPreviewLoading" :error="cvPreviewError" :url="cvPreviewUrl"
      :format="cvPreviewFormat" :applicant="cvPreviewApplicant" @close="closeCvPreview" @download="downloadCv"
      @retry="previewCv" />
    <AdminContactDetailModal v-if="selectedContact" v-model:form="contactForm" :contact="selectedContact"
      @close="selectedContact = null" @save="saveContactReview" />
  </div>
</template>

<style scoped>
:global(body) {
  margin: 0;
  background: #f4f7f5;
  color: #23332a;
}

.admin-login {
  min-height: 100vh;
  display: grid;
  place-items: center;
  padding: 24px;
  background-size: cover;
  background-position: center;
  background-repeat: no-repeat;
}

.login-card {
  width: min(100%, 430px);
  padding: 42px;
  border: 1px solid #e4eae5;
  border-radius: 20px;
  background: #fff;
  box-shadow: 0 24px 70px #173a2514;
}

.brand-mark {
  width: 82px;
  height: 82px;
  display: grid;
  place-items: center;
  border-radius: 16px;
  color: #fff;
  font-weight: 800;
  text-decoration: none;
  letter-spacing: -.08em;
}

.brand-mark img {
  width: 100%;
  height: 100%;
  object-fit: contain;
  border-radius: inherit;
}

.brand-mark.small {
  width: 40px;
  height: 40px;
  border-radius: 12px;
  font-size: .88rem;
  flex: 0 0 auto;
}

.eyebrow {
  margin: 0 0 8px;
  color: #16834b;
  font-size: 10px;
  font-weight: 800;
  letter-spacing: .14em;
}

.login-card .eyebrow {
  margin-top: 24px;
}

.login-card h1 {
  margin: 0;
  color: #183825;
  font-size: 25px;
  letter-spacing: -.03em;
}

.login-copy {
  margin: 8px 0 28px;
  color: #7a8b7f;
  font-size: 13px;
}

.login-card label {
  display: flex;
  flex-direction: column;
  gap: 7px;
  color: #405348;
  font-size: 12px;
  font-weight: 700;
}

.login-card input {
  width: 100%;
  padding: 11px 12px;
  border: 1px solid #dfe8e1;
  border-radius: 9px;
  outline: 0;
  background: #fff;
  color: #24352b;
  font: inherit;
  font-size: 13px;
}

.login-card input {
  margin: 7px 0 18px;
}

.login-card input:focus {
  border-color: #16834b;
  box-shadow: 0 0 0 3px #16834b18;
}

.primary-button,
.secondary-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  min-height: 40px;
  padding: 0 15px;
  border: 1px solid #08733c;
  border-radius: 9px;
  background: #08733c;
  color: #fff;
  font: inherit;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
  transition: .15s ease;
}

.primary-button:hover {
  background: #075d32;
  border-color: #075d32;
}

.primary-button:disabled {
  opacity: .6;
  cursor: wait;
}

.primary-button.wide {
  width: 100%;
  min-height: 46px;
}

.secondary-button {
  border-color: #dce5df;
  background: #fff;
  color: #43574b;
}

.secondary-button:hover {
  background: #f4f8f5;
}

.back-link {
  display: block;
  margin-top: 22px;
  color: #6d8073;
  text-align: center;
  font-size: 12px;
  text-decoration: none;
}

.admin-shell {
  min-height: 100vh;
  display: grid;
  grid-template-columns: 248px minmax(0, 1fr);
  background: #f4f7f5;
}

.admin-sidebar {
  position: sticky;
  top: 0;
  display: flex;
  flex-direction: column;
  height: 100vh;
  padding: 24px 15px 18px;
  background: #10251a;
  color: #d8e6dc;
}

.sidebar-brand {
  display: flex;
  align-items: center;
  gap: 11px;
  padding: 0 7px 27px;
  color: #fff;
  text-decoration: none;
}

.sidebar-brand strong,
.sidebar-brand small {
  display: block;
}

.sidebar-brand strong {
  font-size: 11px;
  letter-spacing: .08em;
}

.sidebar-brand small {
  margin-top: 3px;
  color: #8ca497;
  font-size: 9px;
  letter-spacing: .16em;
}

.nav-caption {
  padding: 0 12px;
  color: #739080;
  font-size: 9px;
  font-weight: 800;
  letter-spacing: .15em;
}

.admin-nav {
  display: grid;
  gap: 5px;
}

.admin-nav button {
  display: flex;
  align-items: center;
  gap: 11px;
  width: 100%;
  padding: 11px 12px;
  border: 0;
  border-radius: 9px;
  background: transparent;
  color: #9db1a4;
  text-align: left;
  font: inherit;
  font-size: 12px;
  cursor: pointer;
}

.admin-nav button:hover,
.admin-nav button.active {
  background: #1c3d2a;
  color: #fff;
}

.nav-dot {
  width: 7px;
  height: 7px;
  border: 1px solid #779280;
  border-radius: 50%;
}

.admin-nav button.active .nav-dot {
  border-color: #9bdd68;
  background: #9bdd68;
}

.nav-count {
  margin-left: auto;
  padding: 2px 6px;
  border-radius: 20px;
  background: #dcefdc;
  color: #17542e;
  font-size: 10px;
}

.sidebar-bottom {
  display: grid;
  gap: 9px;
  margin-top: auto;
  padding: 13px 10px 0;
  border-top: 1px solid #294133;
}

.public-link,
.logout-button {
  padding: 8px 0;
  border: 0;
  background: transparent;
  color: #9db1a4;
  text-align: left;
  font: inherit;
  font-size: 11px;
  text-decoration: none;
  cursor: pointer;
}

.public-link:hover,
.logout-button:hover {
  color: #fff;
}

.admin-main {
  min-width: 0;
  padding: 0 34px 42px;
}

.topbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  min-height: 105px;
  margin-bottom: 24px;
  border-bottom: 1px solid #e4ebe6;
}

.topbar h1 {
  margin: 0;
  color: #183825;
  font-size: 25px;
  letter-spacing: -.04em;
}

.topbar .eyebrow {
  margin-bottom: 4px;
}

.user-chip {
  display: inline-flex;
  align-items: center;
  gap: 9px;
  color: #63766a;
  font-size: 11px;
  font-weight: 600;
}

.user-avatar {
  display: grid;
  width: 33px;
  height: 33px;
  place-items: center;
  border-radius: 50%;
  background: #dcefe1;
  color: #08733c;
  font-weight: 800;
}

.section-content {
  max-width: 1500px;
  margin: auto;
}

.alert {
  display: flex;
  justify-content: space-between;
  gap: 14px;
  padding: 12px 14px;
  border-radius: 10px;
  font-size: 12px;
}

.alert.error {
  border: 1px solid #f3d4d0;
  background: #fff3f1;
  color: #a53d32;
}

.alert.success {
  border: 1px solid #d4ead7;
  background: #f1faf2;
  color: #247340;
}

.page-alert {
  margin: -10px 0 18px;
}

.alert button {
  border: 0;
  background: none;
  color: inherit;
  font-size: 18px;
  cursor: pointer;
}

.stat-grid {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 14px;
}

.stat-card {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  min-height: 116px;
  padding: 18px 15px;
  border: 1px solid #e5ece7;
  border-radius: 13px;
  background: #fff;
  box-shadow: 0 5px 16px #173a2506;
}

.stat-icon {
  display: grid;
  flex: 0 0 36px;
  width: 36px;
  height: 36px;
  place-items: center;
  border-radius: 11px;
  font-size: 10px;
  font-weight: 800;
}

.stat-icon.green {
  background: #e4f4e8;
  color: #16763d;
}

.stat-icon.blue {
  background: #e6f0fb;
  color: #356eae;
}

.stat-icon.amber {
  background: #fff2dd;
  color: #a56a11;
}

.stat-icon.violet {
  background: #f0eafd;
  color: #6e50a9;
}

.stat-icon.coral {
  background: #fde9e5;
  color: #b65142;
}

.stat-card p {
  margin: 0 0 5px;
  color: #708176;
  font-size: 10px;
}

.stat-card strong {
  display: block;
  color: #1c3425;
  font-size: 23px;
  line-height: 1.1;
}

.stat-card small {
  display: block;
  margin-top: 6px;
  color: #8a9a8f;
  font-size: 9px;
}

.report-panel,
.table-panel {
  margin-top: 18px;
  border: 1px solid #e5ece7;
  border-radius: 13px;
  background: #fff;
  box-shadow: 0 5px 16px #173a2506;
}

.report-panel {
  padding: 22px;
}

.panel-heading {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
}

.panel-heading h2 {
  margin: 0;
  color: #21392a;
  font-size: 15px;
}

.panel-heading p {
  margin: 5px 0 0;
  color: #829087;
  font-size: 10px;
}

.chart {
  display: flex;
  align-items: end;
  justify-content: space-around;
  gap: 18px;
  min-height: 185px;
  margin: 25px 0 8px;
  padding: 0 12px;
  border-bottom: 1px solid #e7eee9;
}

.chart-column {
  display: flex;
  flex: 1;
  flex-direction: column;
  align-items: center;
  gap: 9px;
}

.bar-stack {
  display: flex;
  align-items: end;
  gap: 5px;
  height: 155px;
}

.bar {
  display: block;
  width: 17px;
  min-height: 3px;
  border-radius: 5px 5px 0 0;
  transition: height .25s ease;
}

.bar.applications,
.legend-dot.green-bg {
  background: #18834a;
}

.bar.contacts,
.legend-dot.blue-bg {
  background: #78abd9;
}

.chart-column small {
  padding-bottom: 8px;
  color: #829087;
  font-size: 9px;
}

.chart-legend {
  display: flex;
  justify-content: center;
  gap: 22px;
  color: #748378;
  font-size: 10px;
}

.chart-legend span {
  display: inline-flex;
  align-items: center;
  gap: 6px;
}

.legend-dot {
  display: inline-block;
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.table-toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin: 0 0 16px;
}

.search-box {
  display: flex;
  align-items: center;
  gap: 8px;
  width: min(100%, 360px);
  padding: 0 12px;
  border: 1px solid #e2eae4;
  border-radius: 9px;
  background: #fff;
  color: #829087;
}

.search-box input {
  width: 100%;
  height: 40px;
  border: 0;
  outline: 0;
  font: inherit;
  font-size: 12px;
  background: transparent;
  color: #23332a;
}

.table-panel {
  overflow-x: auto;
  margin: 0;
}

table {
  width: 100%;
  border-collapse: collapse;
  text-align: left;
  font-size: 11px;
}

th {
  padding: 13px 15px;
  border-bottom: 1px solid #e8eee9;
  background: #f9fbf9;
  color: #839087;
  font-size: 9px;
  font-weight: 800;
  letter-spacing: .07em;
  text-transform: uppercase;
  white-space: nowrap;
}

td {
  padding: 12px 15px;
  border-bottom: 1px solid #eff3f0;
  color: #56675c;
  white-space: nowrap;
}

tbody tr:last-child td {
  border-bottom: 0;
}

.item-cell {
  display: flex;
  align-items: center;
  gap: 10px;
  min-width: 170px;
}

.item-cell img {
  width: 36px;
  height: 36px;
  border: 1px solid #edf1ed;
  border-radius: 8px;
  object-fit: cover;
}

.item-cell strong,
.item-cell small,
.text-cell strong,
.text-cell small {
  display: block;
}

.item-cell strong,
.text-cell strong {
  max-width: 290px;
  overflow: hidden;
  color: #2c4033;
  font-size: 11px;
  text-overflow: ellipsis;
}

.item-cell small,
.text-cell small,
.subline {
  margin-top: 4px;
  color: #95a198;
  font-size: 9px;
}

.text-cell {
  min-width: 140px;
  max-width: 300px;
  white-space: normal;
}

.status-pill {
  display: inline-flex;
  align-items: center;
  padding: 4px 8px;
  border-radius: 20px;
  background: #eff3f0;
  color: #65756a;
  font-size: 9px;
  font-weight: 700;
  white-space: nowrap;
}

.status-pill.active,
.status-pill.published,
.status-pill.open,
.status-pill.answered,
.status-pill.accepted {
  background: #e6f5e9;
  color: #267343;
}

.status-pill.draft,
.status-pill.new,
.status-pill.unanswered {
  background: #fff3dd;
  color: #916319;
}

.status-pill.inactive,
.status-pill.archived,
.status-pill.closed,
.status-pill.rejected,
.status-pill.withdrawn {
  background: #eff1f0;
  color: #748078;
}

.status-pill.out_of_stock,
.status-pill.interview,
.status-pill.processing,
.status-pill.reviewing {
  background: #e8f1fb;
  color: #3c6f9e;
}

.actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}

.actions button,
.table-link {
  padding: 4px 2px;
  border: 0;
  background: transparent;
  color: #177244;
  font: inherit;
  font-size: 10px;
  font-weight: 700;
  cursor: pointer;
}

.actions .danger-text {
  color: #ac5148;
}

.clickable-row {
  cursor: pointer;
}

.clickable-row:hover {
  background: #f8fbf8;
}

.message-preview {
  max-width: 240px;
  overflow: hidden;
  text-overflow: ellipsis;
}

.muted {
  color: #a1aaa4;
  font-size: 10px;
}

.empty-state {
  padding: 45px 12px;
  color: #8b9990;
  text-align: center;
}

.table-footnote {
  margin: 0;
  padding: 12px 15px;
  border-top: 1px solid #eff3f0;
  color: #8b9990;
  font-size: 9px;
}

.pagination {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin-top: 14px;
  color: #819087;
  font-size: 10px;
}

.pagination>div {
  display: flex;
  gap: 8px;
}

.pagination .secondary-button {
  min-height: 34px;
}

.pagination .secondary-button:disabled {
  opacity: .45;
  cursor: default;
}

.loading-state {
  padding: 60px 20px;
  color: #7e8d82;
  text-align: center;
  font-size: 12px;
}

@media (max-width: 1200px) {
  .stat-grid {
    grid-template-columns: repeat(3, 1fr);
  }

  .admin-main {
    padding-inline: 23px;
  }
}

@media (max-width: 800px) {
  .admin-shell {
    grid-template-columns: 1fr;
  }

  .admin-sidebar {
    position: static;
    height: auto;
    padding: 12px;
  }

  .sidebar-brand {
    padding-bottom: 12px;
  }

  .nav-caption,
  .sidebar-bottom {
    display: none;
  }

  .admin-nav {
    display: flex;
    overflow-x: auto;
  }

  .admin-nav button {
    flex: 0 0 auto;
    width: auto;
  }

  .admin-main {
    padding: 0 14px 30px;
  }

  .topbar {
    min-height: 80px;
  }

  .topbar h1 {
    font-size: 21px;
  }

  .stat-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .table-toolbar {
    align-items: stretch;
    flex-wrap: wrap;
  }

  .search-box {
    width: 100%;
  }
}

@media (max-width: 520px) {
  .login-card {
    padding: 28px 22px;
  }

  .stat-grid {
    grid-template-columns: 1fr;
  }

  .stat-card {
    min-height: 92px;
  }

  .topbar-right {
    display: none;
  }

  .chart {
    gap: 5px;
    padding-inline: 0;
  }

  .bar {
    width: 11px;
  }

  .chart-legend {
    gap: 12px;
  }
}
</style>
