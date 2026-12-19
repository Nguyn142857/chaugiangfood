<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AdminApplicationDetailModal from '../applications/AdminApplicationDetailModal.vue'
import AdminCvPreviewModal from '../applications/AdminCvPreviewModal.vue'
import AdminApplicationsPage from '../applications/AdminApplicationsPage.vue'
import AdminCategoryEditorModal from '../categories/AdminCategoryEditorModal.vue'
import AdminCategoriesPage from '../categories/AdminCategoriesPage.vue'
import AdminCertificationEditorModal from '../certifications/AdminCertificationEditorModal.vue'
import AdminCertificationsPage from '../certifications/AdminCertificationsPage.vue'
import AdminContactDetailModal from '../contacts/AdminContactDetailModal.vue'
import AdminPackagingKindEditorModal from '../packaging-types/AdminPackagingKindEditorModal.vue'
import AdminPackagingKindsPage from '../packaging-types/AdminPackagingKindsPage.vue'
import AdminPackagingNodeEditorModal from '../packaging-types/AdminPackagingNodeEditorModal.vue'
import AdminPackagingNodesPage from '../packaging-types/AdminPackagingNodesPage.vue'
import AdminPackagingTypeEditorModal from '../packaging-types/AdminPackagingTypeEditorModal.vue'
import AdminPackagingTypesPage from '../packaging-types/AdminPackagingTypesPage.vue'
import AdminContactsPage from '../contacts/AdminContactsPage.vue'
import AdminArticleEditorModal from '../news/AdminArticleEditorModal.vue'
import AdminNewsPage from '../news/AdminNewsPage.vue'
import AdminNewsContentTypeEditorModal from '../news-types/AdminNewsContentTypeEditorModal.vue'
import AdminNewsContentTypesPage from '../news-types/AdminNewsContentTypesPage.vue'
import AdminOverviewPage from '../overview/AdminOverviewPage.vue'
import AdminProductEditorModal from '../products/AdminProductEditorModal.vue'
import AdminProductionModelEditorModal from '../product-specs/AdminProductionModelEditorModal.vue'
import AdminProductionModelsPage from '../product-specs/AdminProductionModelsPage.vue'
import AdminShelfLifeOptionEditorModal from '../product-specs/AdminShelfLifeOptionEditorModal.vue'
import AdminShelfLifeOptionsPage from '../product-specs/AdminShelfLifeOptionsPage.vue'
import AdminProductsPage from '../products/AdminProductsPage.vue'
import AdminRecruitmentEditorModal from '../recruitments/AdminRecruitmentEditorModal.vue'
import AdminRecruitmentsPage from '../recruitments/AdminRecruitmentsPage.vue'
import BackgoundImage from '../../../assets/social image - square/aboutushome2.jpg'
import CGlogo from '../../../assets/logo.png'
import type {
  Applicant,
  AdminCategory,
  AdminCertification,
  AdminNewsContentType,
  AdminPackagingKind,
  AdminPackagingNode,
  AdminPackagingType,
  AdminProductionModel,
  AdminShelfLifeOption,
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
  CertificationEditorForm,
  ContactReviewForm,
  NewsContentTypeEditorForm,
  PackagingKindEditorForm,
  PackagingNodeEditorForm,
  PackagingTypeEditorForm,
  ProductEditorForm,
  ProductionModelEditorForm,
  ShelfLifeOptionEditorForm,
  ProductCategoryEditorForm,
  RecruitmentEditorForm
} from '../shared/form-types'
import '../shared/admin-pages.css'
import { resolveUploadUrl } from '../../../services/api'
import { createAdminRequest } from '../../../services/admin/client'
import { loginAdmin } from '../../../services/admin/auth'
import { createAdminProductsApi } from '../../../services/admin/products'
import { createAdminCategoriesApi } from '../../../services/admin/categories'
import { createAdminNewsApi } from '../../../services/admin/news'
import { createAdminRecruitmentsApi } from '../../../services/admin/recruitments'
import { createAdminApplicationsApi } from '../../../services/admin/applications'
import { createAdminContactsApi } from '../../../services/admin/contacts'
import { createAdminReportsApi } from '../../../services/admin/reports'
import { createAdminUploadsApi } from '../../../services/admin/uploads'
import { createAdminCertificationsApi } from '../../../services/admin/certifications'
import {
  createAdminPackagingKindsApi, createAdminPackagingMaterialsApi, createAdminPackagingStylesApi,
  createAdminPackagingTypesApi
} from '../../../services/admin/packagingTypes'
import {
  createAdminNewsContentTypesApi, createAdminProductionModelsApi, createAdminShelfLifeOptionsApi
} from '../../../services/admin/productSpecOptions'
import { loadNewsContentTypes, newsContentTypes } from '../../news/newsContentTypes'
import { loadProductionModels } from '../../products/productionModels'
import { loadPackagingTypes, packagingKinds, packagingMaterials } from '../../products/packagingTypes'

interface PageResult<T> {
  content: T[]
  totalElements: number
  totalPages: number
}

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
const sidebarCollapsed = ref(localStorage.getItem('cgf-admin-sidebar-collapsed') === 'true')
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
const certifications = ref<AdminCertification[]>([])
const packagingTypeItems = ref<AdminPackagingType[]>([])
const packagingKindItems = ref<AdminPackagingKind[]>([])
const packagingMaterialItems = ref<AdminPackagingNode[]>([])
const packagingStyleItems = ref<AdminPackagingNode[]>([])
const productionModelItems = ref<AdminProductionModel[]>([])
const shelfLifeItems = ref<AdminShelfLifeOption[]>([])
const newsContentTypeItems = ref<AdminNewsContentType[]>([])
const recruitments = ref<Recruitment[]>([])
const applicants = ref<Applicant[]>([])
const contacts = ref<Contact[]>([])

const sectionLabels: Record<Section, string> = {
  overview: 'Tổng quan',
  products: 'Sản phẩm',
  'product-categories': 'Danh mục sản phẩm',
  certifications: 'Chứng nhận',
  'packaging-types': 'Dung tích & quy cách',
  'packaging-kinds': 'Loại vỏ',
  'packaging-materials': 'Chất liệu',
  'packaging-styles': 'Kiểu bao bì',
  'production-models': 'Nguyên liệu',
  'shelf-life-options': 'Hạn sử dụng',
  news: 'Bài viết',
  'news-categories': 'Danh mục bài viết',
  'news-content-types': 'Loại nội dung',
  recruitments: 'Vị trí tuyển dụng',
  applications: 'Hồ sơ ứng tuyển',
  contacts: 'Phản hồi khách hàng'
}
const sectionIcons: Record<Section, string> = {
  overview: '⌂',
  products: '◆',
  'product-categories': '▦',
  certifications: '✓',
  'packaging-types': '▣',
  'packaging-kinds': '◍',
  'packaging-materials': '◐',
  'packaging-styles': '◇',
  'production-models': '⚙',
  'shelf-life-options': '◷',
  news: '▤',
  'news-categories': '≡',
  'news-content-types': '◈',
  recruitments: '♢',
  applications: '♙',
  contacts: '◌'
}
const sectionDescriptions: Record<Section, string> = {
  overview: 'Theo dõi hiệu suất và hoạt động mới nhất',
  products: 'Quản lý danh mục và thông tin sản phẩm',
  'product-categories': 'Tổ chức các nhóm sản phẩm',
  certifications: 'Thư viện chứng nhận dùng chung cho sản phẩm',
  'packaging-types': 'Cấp 4 của bao bì: dung tích theo vỏ / chất liệu / kiểu, kèm quy cách đóng thùng, container và MOQ',
  'packaging-kinds': 'Cấp 1 của bao bì: loại vỏ (Lon, Chai ...), tên và đơn vị đếm theo ngôn ngữ',
  'packaging-materials': 'Cấp 2 của bao bì: chất liệu của từng loại vỏ (nhôm, PET, thủy tinh ...)',
  'packaging-styles': 'Cấp 3 của bao bì: kiểu của từng chất liệu (Slim, Standard, Sleek, Vuông ...)',
  'production-models': 'Các lựa chọn nguyên liệu / mô hình sản xuất (OEM, ODM ...) cho sản phẩm',
  'shelf-life-options': 'Các mốc hạn sử dụng (số tháng) cho sản phẩm',
  news: 'Quản lý tin tức và sự kiện',
  'news-categories': 'Quản lý danh mục nội dung',
  'news-content-types': 'Các loại nội dung bài viết (Tin tức, Sự kiện ...) và đường dẫn của từng loại',
  recruitments: 'Quản lý vị trí tuyển dụng',
  applications: 'Xem và xử lý hồ sơ ứng tuyển',
  contacts: 'Theo dõi và phản hồi khách hàng'
}
/** Thanh điều hướng chia theo phần: mỗi nhóm gom các mục cùng một phần của website. */
const navGroups: { label: string, sections: Section[] }[] = [
  { label: '', sections: ['overview'] },
  {
    label: 'SẢN PHẨM',
    sections: [
      'products', 'product-categories',
      'packaging-kinds', 'packaging-materials', 'packaging-styles', 'packaging-types',
      'production-models', 'shelf-life-options', 'certifications'
    ]
  },
  { label: 'TIN TỨC', sections: ['news', 'news-categories', 'news-content-types'] },
  { label: 'TUYỂN DỤNG', sections: ['recruitments', 'applications'] },
  { label: 'KHÁCH HÀNG', sections: ['contacts'] }
]

const productForm = reactive<ProductEditorForm>({
  id: 0,
  sku: '',
  name: '',
  nameEn: '',
  nameZh: '',
  slug: '',
  shortDescription: '',
  shortDescriptionEn: '',
  shortDescriptionZh: '',
  description: '',
  descriptionEn: '',
  descriptionZh: '',
  volume: '',
  packingSpecification: '',
  packingSpecificationEn: '',
  packingSpecificationZh: '',
  safetyCertificate: '',
  safetyCertificateImageUrls: [],
  certificationIds: [],
  sellingPoints: '',
  sellingPointsEn: '',
  sellingPointsZh: '',
  packagingType: '',
  productionModel: '',
  shelfLifeMonths: '',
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
  titleZh: '',
  slug: '',
  summary: '',
  summaryEn: '',
  summaryZh: '',
  content: '',
  contentEn: '',
  contentZh: '',
  imageUrl: '',
  videoUrl: '',
  seoTitle: '',
  seoTitleEn: '',
  seoTitleZh: '',
  seoDescription: '',
  seoDescriptionEn: '',
  seoDescriptionZh: '',
  newsCategoryId: '',
  eventType: 'NEWS',
  status: 'DRAFT' as NewsStatus,
  featured: false
})

const categoryForm = reactive<CategoryEditorForm>({
  id: 0,
  name: '',
  nameEn: '',
  nameZh: '',
  slug: '',
  description: '',
  descriptionEn: '',
  descriptionZh: '',
  imageUrl: '',
  sortOrder: '0',
  active: true
})

const recruitmentForm = reactive<RecruitmentEditorForm>({
  id: 0,
  positionCode: '',
  positionName: '',
  positionNameEn: '',
  positionNameZh: '',
  department: '',
  location: '',
  employmentType: 'FULL_TIME' as Recruitment['employmentType'],
  quantity: '1',
  requirements: '',
  requirementsEn: '',
  requirementsZh: '',
  benefits: '',
  benefitsEn: '',
  benefitsZh: '',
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

const editor = ref<'product' | 'article' | 'category' | 'certification' | 'packaging-type' | 'packaging-kind' | 'packaging-node' | 'production-model' | 'shelf-life' | 'news-content-type' | 'recruitment' | null>(null)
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

const resolveAdminImageUrl = (url: string | null | undefined) => resolveUploadUrl(url) ?? undefined

const maxMonthlyActivity = computed(() =>
  Math.max(1, ...(report.value?.monthlyActivity.map(
    (item) => item.applications + item.contacts
  ) || []))
)

async function uploadAdminImage(
  file: File,
  folder: 'news' | 'products' | 'categories' | 'certifications',
  updateForm = true
): Promise<string | null> {
  errorMessage.value = ''
  if (!file.type.startsWith('image/')) {
    errorMessage.value = 'Vui lòng chọn một tập tin ảnh.'
    return null
  }
  if (file.size > 10 * 1024 * 1024) {
    errorMessage.value = 'Kích thước ảnh không được vượt quá 10 MB.'
    return null
  }

  if (folder === 'categories') categoryImageUploading.value = true
  if (folder === 'certifications') certificationImageUploading.value = true
  try {
    const result = await adminUploads.upload<{ url: string }>(file, folder)
    if (updateForm) {
      if (folder === 'news') articleForm.imageUrl = result.url
      if (folder === 'products') productForm.thumbnailUrl = result.url
      if (folder === 'categories') categoryForm.imageUrl = result.url
      if (folder === 'certifications') certificationForm.certificateUrl = result.url
    }
    return result.url
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải ảnh lên.'
    return null
  } finally {
    if (folder === 'categories') categoryImageUploading.value = false
    if (folder === 'certifications') certificationImageUploading.value = false
  }
}

async function uploadCroppedArticleImage(file: File): Promise<string> {
  const url = await uploadAdminImage(file, 'news', false)
  if (!url) throw new Error(errorMessage.value || 'Không thể tải ảnh đã cắt lên.')
  return url
}

async function uploadAdditionalProductImages(files: File[]) {
  for (const file of files) {
    if (!file.type.startsWith('image/') || file.size > 10 * 1024 * 1024) {
      errorMessage.value = 'Ảnh phụ phải là tập tin ảnh dung lượng không vượt quá 10 MB.'
      continue
    }
    try {
      const result = await adminUploads.upload<{ url: string }>(file, 'products')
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

const MAX_SAFETY_CERTIFICATE_IMAGES = 10

// Ảnh chứng nhận an toàn: có thể dùng thay cho, hoặc kèm theo, phần chữ
async function uploadSafetyCertificateImages(files: File[]) {
  for (const file of files) {
    if (productForm.safetyCertificateImageUrls.length >= MAX_SAFETY_CERTIFICATE_IMAGES) {
      errorMessage.value = `Chỉ gắn được tối đa ${MAX_SAFETY_CERTIFICATE_IMAGES} ảnh chứng nhận.`
      break
    }
    if (!file.type.startsWith('image/') || file.size > 10 * 1024 * 1024) {
      errorMessage.value = 'Ảnh chứng nhận phải là tập tin ảnh dung lượng không vượt quá 10 MB.'
      continue
    }
    try {
      const result = await adminUploads.upload<{ url: string }>(file, 'products')
      productForm.safetyCertificateImageUrls.push(result.url)
    } catch (error) {
      errorMessage.value = error instanceof Error ? error.message : 'Không thể tải ảnh chứng nhận lên.'
    }
  }
}

async function login() {
  errorMessage.value = ''
  loginPending.value = true
  try {
    const result = await loginAdmin(email.value.trim(), password.value)
    const expiresInSeconds = typeof result.expiresIn === 'number' && result.expiresIn > 0
      ? result.expiresIn
      : SIX_DAYS_SECONDS
    token.value = result.accessToken
    localStorage.setItem(ADMIN_TOKEN_KEY, token.value)
    localStorage.setItem(ADMIN_TOKEN_EXPIRES_AT_KEY, String(Date.now() + expiresInSeconds * 1000))
    password.value = ''
    await loadSection(sectionFromRoute(route.path))
    await syncArticleRoute()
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

const adminRequest = createAdminRequest(() => token.value, logout)
const adminProducts = createAdminProductsApi(adminRequest)
const adminCategories = createAdminCategoriesApi(adminRequest)
const adminNews = createAdminNewsApi(adminRequest)
const adminRecruitments = createAdminRecruitmentsApi(adminRequest)
const adminApplications = createAdminApplicationsApi(adminRequest, () => token.value)
const adminContacts = createAdminContactsApi(adminRequest)
const adminReports = createAdminReportsApi(adminRequest)
const adminUploads = createAdminUploadsApi(adminRequest)
const adminCertifications = createAdminCertificationsApi(adminRequest)
const adminPackagingTypes = createAdminPackagingTypesApi(adminRequest)
const adminPackagingKinds = createAdminPackagingKindsApi(adminRequest)
const adminPackagingMaterials = createAdminPackagingMaterialsApi(adminRequest)
const adminPackagingStyles = createAdminPackagingStylesApi(adminRequest)
const adminProductionModels = createAdminProductionModelsApi(adminRequest)
const adminShelfLifeOptions = createAdminShelfLifeOptionsApi(adminRequest)
const adminNewsContentTypes = createAdminNewsContentTypesApi(adminRequest)

function toggleSidebar() {
  sidebarCollapsed.value = !sidebarCollapsed.value
  localStorage.setItem('cgf-admin-sidebar-collapsed', String(sidebarCollapsed.value))
}

async function loadSection(section: Section, page = 0) {
  activeSection.value = section
  const sectionRoutes: Record<Section, string> = {
    overview: '/admin/dashboard',
    products: '/admin/product',
    'product-categories': '/admin/catelogyproduct',
    certifications: '/admin/certifications',
    'packaging-types': '/admin/packaging-types',
    'packaging-kinds': '/admin/packaging-kinds',
    'packaging-materials': '/admin/packaging-materials',
    'packaging-styles': '/admin/packaging-styles',
    'production-models': '/admin/production-models',
    'shelf-life-options': '/admin/shelf-life-options',
    news: '/admin/news',
    'news-categories': '/admin/news-categories',
    'news-content-types': '/admin/news-content-types',
    recruitments: '/admin/recruitments',
    applications: '/admin/applications',
    contacts: '/admin/contacts'
  }
  // Trang sửa bài /admin/news/{slug} thuộc mục "news": giữ nguyên URL
  const onArticlePage = section === 'news' && Boolean(articleRouteSlug.value)
  if (route.path !== sectionRoutes[section] && !onArticlePage) {
    void router.replace(sectionRoutes[section])
  }
  currentPage.value = page
  errorMessage.value = ''
  successMessage.value = ''
  loading.value = true
  // Tên loại nội dung bài viết cho danh sách bài, trang tổng quan và form bài viết
  if (section === 'overview' || section === 'news') void loadNewsContentTypes().catch(() => undefined)
  try {
    if (section === 'overview') {
      const [nextReport, applicationResult, contactResult, articleResult, recruitmentResult, productResult] = await Promise.all([
        adminReports.get<Report>(),
        adminApplications.list<PageResult<Applicant>>(0, 5),
        adminContacts.list<PageResult<Contact>>(0, 5),
        adminNews.list<PageResult<Article>>(0, 4),
        adminRecruitments.list<PageResult<Recruitment>>(0, 4),
        adminProducts.list<PageResult<Product>>(0, 4)
      ])
      report.value = nextReport
      applicants.value = applicationResult.content
      contacts.value = contactResult.content
      articles.value = articleResult.content
      recruitments.value = recruitmentResult.content
      products.value = productResult.content.map((item) => ({
        ...item,
        thumbnailUrl: resolveAdminImageUrl(item.thumbnailUrl || item.additionalImageUrls?.[0]),
        additionalImageUrls: (item.additionalImageUrls || [])
          .map((url) => resolveAdminImageUrl(url))
          .filter((url): url is string => Boolean(url))
      }))
    } else if (section === 'products') {
      await loadProductCategoryOptions()
      const result = await adminProducts.list<PageResult<Product>>(
        page,
        PAGE_SIZE,
        productCategoryFilter.value
      )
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
      productCategories.value = await adminCategories.list<AdminCategory[]>('product')
      totalElements.value = productCategories.value.length
    } else if (section === 'certifications') {
      await loadCertifications()
      totalElements.value = certifications.value.length
    } else if (section === 'packaging-types') {
      // Kèm danh sách loại vỏ để ghép tên / đơn vị và chọn trong form
      const [items] = await Promise.all([
        adminPackagingTypes.list<AdminPackagingType[]>(),
        loadPackagingTypes(true)
      ])
      packagingTypeItems.value = items
      totalElements.value = packagingTypeItems.value.length
    } else if (section === 'packaging-kinds') {
      const [kinds] = await Promise.all([
        adminPackagingKinds.list<AdminPackagingKind[]>(),
        loadPackagingTypes(true)
      ])
      packagingKindItems.value = kinds
      totalElements.value = packagingKindItems.value.length
    } else if (section === 'packaging-materials' || section === 'packaging-styles') {
      // Kèm danh sách loại vỏ / chất liệu để hiện tên mục cha và chọn trong form
      const [materials, styles] = await Promise.all([
        adminPackagingMaterials.list<AdminPackagingNode[]>(),
        adminPackagingStyles.list<AdminPackagingNode[]>(),
        loadPackagingTypes(true)
      ])
      packagingMaterialItems.value = materials
      packagingStyleItems.value = styles
      totalElements.value = (section === 'packaging-materials' ? materials : styles).length
    } else if (section === 'production-models') {
      await loadProductionModelItems()
      totalElements.value = productionModelItems.value.length
    } else if (section === 'shelf-life-options') {
      await loadShelfLifeItems()
      totalElements.value = shelfLifeItems.value.length
    } else if (section === 'news') {
      newsCategories.value = await adminNews.listCategories<AdminCategory[]>()
      const result = await adminNews.list<PageResult<Article>>(page, PAGE_SIZE)
      articles.value = result.content
      totalPages.value = result.totalPages
      totalElements.value = result.totalElements
    } else if (section === 'news-content-types') {
      newsContentTypeItems.value = await adminNewsContentTypes.list<AdminNewsContentType[]>()
      totalElements.value = newsContentTypeItems.value.length
    } else if (section === 'news-categories') {
      newsCategories.value = await adminCategories.list<AdminCategory[]>('news')
      totalElements.value = newsCategories.value.length
    } else if (section === 'recruitments') {
      const result = await adminRecruitments.list<PageResult<Recruitment>>(page, PAGE_SIZE)
      recruitments.value = result.content
      totalPages.value = result.totalPages
      totalElements.value = result.totalElements
    } else if (section === 'applications') {
      const [result, firstRecruitmentPage] = await Promise.all([
        adminApplications.list<PageResult<Applicant>>(page, PAGE_SIZE),
        adminRecruitments.list<PageResult<Recruitment>>(0, RECRUITMENT_LOOKUP_PAGE_SIZE)
      ])
      const remainingRecruitmentPages = await Promise.all(
        Array.from({ length: Math.max(0, firstRecruitmentPage.totalPages - 1) }, (_, index) =>
          adminRecruitments.list<PageResult<Recruitment>>(
            index + 1,
            RECRUITMENT_LOOKUP_PAGE_SIZE
          )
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
      const result = await adminContacts.list<PageResult<Contact>>(page, PAGE_SIZE)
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

function openDashboardSection(section: 'products' | 'news' | 'recruitments' | 'applications' | 'contacts') {
  void loadSection(section)
}

function resetProductForm() {
  Object.assign(productForm, {
    id: 0, sku: '', name: '', nameEn: '', nameZh: '', slug: '',
    shortDescription: '', shortDescriptionEn: '', shortDescriptionZh: '',
    description: '', descriptionEn: '', descriptionZh: '',
    packingSpecification: '', packingSpecificationEn: '', packingSpecificationZh: '',
    safetyCertificate: '', safetyCertificateImageUrls: [], certificationIds: [],
    sellingPoints: '', sellingPointsEn: '', sellingPointsZh: '',
    packagingType: '', productionModel: '', shelfLifeMonths: '', moq: '',
    volume: '', thumbnailUrl: '', additionalImageUrls: [],
    isFeatured: false, status: 'DRAFT', categories: []
  })
}

async function loadProductCategoryOptions() {
  if (productCategoryOptions.value.length) return
  productCategoryOptions.value = await adminProducts.getProductCategories<ProductCategoryOption[]>()
}

async function openNewProduct() {
  resetProductForm()
  try {
    // Danh mục + thư viện chứng nhận + loại bao bì để chọn trong form
    await Promise.all([
      loadProductCategoryOptions(), loadCertifications(), loadPackagingTypes(),
      loadProductionModelItems(), loadShelfLifeItems()
    ])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải danh mục / chứng nhận / thông số sản phẩm.'
  }
  editor.value = 'product'
}

async function editProduct(item: Product) {
  try {
    // Danh mục + thư viện chứng nhận + loại bao bì để chọn trong form
    await Promise.all([
      loadProductCategoryOptions(), loadCertifications(), loadPackagingTypes(),
      loadProductionModelItems(), loadShelfLifeItems()
    ])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể tải danh mục / chứng nhận / thông số sản phẩm.'
  }
  Object.assign(productForm, {
    id: item.id, sku: item.sku, name: item.name, nameEn: item.nameEn || '',
    nameZh: item.nameZh || '',
    slug: item.slug, shortDescription: item.shortDescription || '',
    shortDescriptionEn: item.shortDescriptionEn || '',
    shortDescriptionZh: item.shortDescriptionZh || '',
    description: item.description || '', descriptionEn: item.descriptionEn || '',
    descriptionZh: item.descriptionZh || '',
    volume: item.volume || '', packingSpecification: item.packingSpecification || '',
    packingSpecificationEn: item.packingSpecificationEn || '',
    packingSpecificationZh: item.packingSpecificationZh || '',
    safetyCertificate: item.productSafetyCertificate || '',
    safetyCertificateImageUrls: (item.safetyCertificateImageUrls || [])
      .map((url) => resolveAdminImageUrl(url))
      .filter((url): url is string => Boolean(url)),
    certificationIds: (item.certifications || []).map((certification) => certification.id),
    sellingPoints: item.sellingPoints || '', sellingPointsEn: item.sellingPointsEn || '',
    sellingPointsZh: item.sellingPointsZh || '',
    packagingType: item.packagingType || '', productionModel: item.productionModel || '',
    shelfLifeMonths: item.shelfLifeMonths ? String(item.shelfLifeMonths) : '', moq: item.moq || '',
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
      nameZh: productForm.nameZh.trim() || null,
      slug: productForm.slug.trim(),
      shortDescription: productForm.shortDescription.trim() || null,
      shortDescriptionEn: productForm.shortDescriptionEn.trim() || null,
      shortDescriptionZh: productForm.shortDescriptionZh.trim() || null,
      description: productForm.description.trim() || null,
      descriptionEn: productForm.descriptionEn.trim() || null,
      descriptionZh: productForm.descriptionZh.trim() || null,
      volume: productForm.volume.trim() || null,
      packingSpecification: productForm.packingSpecification.trim() || null,
      packingSpecificationEn: productForm.packingSpecificationEn.trim() || null,
      packingSpecificationZh: productForm.packingSpecificationZh.trim() || null,
      safetyCertificate: productForm.safetyCertificate.trim() || null,
      safetyCertificateImageUrls: productForm.safetyCertificateImageUrls,
      certificationIds: productForm.certificationIds,
      sellingPoints: productForm.sellingPoints.trim() || null,
      sellingPointsEn: productForm.sellingPointsEn.trim() || null,
      sellingPointsZh: productForm.sellingPointsZh.trim() || null,
      packagingType: productForm.packagingType || null,
      productionModel: productForm.productionModel || null,
      shelfLifeMonths: productForm.shelfLifeMonths ? Number(productForm.shelfLifeMonths) : null,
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
    await adminProducts.save(productForm.id, body)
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
    await adminProducts.remove(item.id)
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
      nameZh: '',
      slug: '',
      description: '',
      descriptionEn: '',
      descriptionZh: '',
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
      nameZh: item.nameZh || '',
      slug: item.slug,
      description: item.description || '',
      descriptionEn: item.descriptionEn || '',
      descriptionZh: item.descriptionZh || '',
      imageUrl: item.imageUrl || '',
      sortOrder: String(item.sortOrder),
      active: item.active
    })
    editor.value = 'category'
}

async function saveCategory() {
    errorMessage.value = ''
    try {
      const body = {
        name: categoryForm.name.trim(),
        nameEn: categoryForm.nameEn.trim() || null,
        nameZh: categoryForm.nameZh.trim() || null,
        slug: categoryForm.slug.trim(),
        description: categoryForm.description.trim() || null,
        descriptionEn: categoryForm.descriptionEn.trim() || null,
        descriptionZh: categoryForm.descriptionZh.trim() || null,
        imageUrl: categoryEditorKind.value === 'product'
          ? categoryForm.imageUrl.trim() || null
          : null,
        sortOrder: Number(categoryForm.sortOrder),
        active: categoryForm.active
      }
      await adminCategories.save(categoryEditorKind.value, categoryForm.id, body)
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
      await adminCategories.remove(item.id, kind)
      successMessage.value = 'Đã xóa danh mục.'
      await loadSection(kind === 'product' ? 'product-categories' : 'news-categories')
    } catch (error) {
      errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa danh mục.'
  }
}

// ---- Thư viện chứng nhận -------------------------------------------------
const certificationImageUploading = ref(false)
const certificationForm = reactive<CertificationEditorForm>({
  id: 0, certName: '', certCode: '', issuedBy: '', certificateNumber: '',
  issuedDate: '', validUntil: '', certificateUrl: '', notes: ''
})

async function loadCertifications() {
  const items = await adminCertifications.list<AdminCertification[]>()
  certifications.value = items.map((item) => ({
    ...item,
    certificateUrl: resolveAdminImageUrl(item.certificateUrl) ?? null
  }))
}

function openNewCertification() {
  Object.assign(certificationForm, {
    id: 0, certName: '', certCode: '', issuedBy: '', certificateNumber: '',
    issuedDate: '', validUntil: '', certificateUrl: '', notes: ''
  })
  editor.value = 'certification'
}

function editCertification(item: AdminCertification) {
  Object.assign(certificationForm, {
    id: item.id,
    certName: item.certName,
    certCode: item.certCode,
    issuedBy: item.issuedBy || '',
    certificateNumber: item.certificateNumber || '',
    issuedDate: item.issuedDate || '',
    validUntil: item.validUntil || '',
    certificateUrl: item.certificateUrl || '',
    notes: item.notes || ''
  })
  editor.value = 'certification'
}

async function saveCertification() {
  errorMessage.value = ''
  try {
    await adminCertifications.save(certificationForm.id, {
      certName: certificationForm.certName.trim(),
      certCode: certificationForm.certCode.trim() || null,
      issuedBy: certificationForm.issuedBy.trim() || null,
      certificateNumber: certificationForm.certificateNumber.trim() || null,
      issuedDate: certificationForm.issuedDate || null,
      validUntil: certificationForm.validUntil || null,
      certificateUrl: certificationForm.certificateUrl.trim() || null,
      notes: certificationForm.notes.trim() || null
    })
    editor.value = null
    successMessage.value = 'Đã lưu chứng nhận.'
    await loadSection('certifications')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu chứng nhận.'
  }
}

async function deleteCertification(item: AdminCertification) {
  const usage = item.productCount ? ` Chứng nhận đang được ${item.productCount} sản phẩm sử dụng và sẽ bị gỡ khỏi các sản phẩm đó.` : ''
  if (!window.confirm(`Xóa chứng nhận "${item.certName}"?${usage}`)) return
  try {
    await adminCertifications.remove(item.id)
    successMessage.value = 'Đã xóa chứng nhận.'
    await loadSection('certifications')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa chứng nhận.'
  }
}

// ---- Loại bao bì (lon / chai) --------------------------------------------
const packagingTypeForm = reactive<PackagingTypeEditorForm>({
  id: 0, code: '', kind: '', material: '', sizeMl: '', style: '', containerFeet: '', sortOrder: '0', options: []
})

function openNewPackagingType() {
  const kind = packagingKinds.value[0]?.code || ''
  const materials = packagingMaterials.value.filter((item) => item.parentCode === kind)
  Object.assign(packagingTypeForm, {
    id: 0, code: '', kind, material: materials.length === 1 ? materials[0].code : '',
    sizeMl: '', style: '', containerFeet: '', sortOrder: '0',
    options: [{ unitsPerCarton: '24', cartonsPerContainer: '' }]
  })
  editor.value = 'packaging-type'
}

function editPackagingType(item: AdminPackagingType) {
  Object.assign(packagingTypeForm, {
    id: item.id,
    code: item.code,
    kind: item.kind,
    material: item.material,
    sizeMl: String(item.sizeMl),
    style: item.style || '',
    containerFeet: item.containerFeet ? String(item.containerFeet) : '',
    sortOrder: String(item.sortOrder ?? 0),
    options: item.options.map((option) => ({
      unitsPerCarton: String(option.unitsPerCarton),
      cartonsPerContainer: option.cartonsPerContainer ? String(option.cartonsPerContainer) : ''
    }))
  })
  editor.value = 'packaging-type'
}

async function savePackagingType() {
  errorMessage.value = ''
  const toNumber = (value: string) => value.trim() ? Number(value) : null
  try {
    await adminPackagingTypes.save(packagingTypeForm.id, {
      code: packagingTypeForm.code.trim(),
      material: packagingTypeForm.material,
      sizeMl: Number(packagingTypeForm.sizeMl),
      style: packagingTypeForm.style || null,
      containerFeet: toNumber(packagingTypeForm.containerFeet),
      sortOrder: toNumber(packagingTypeForm.sortOrder) ?? 0,
      options: packagingTypeForm.options.map((option) => ({
        unitsPerCarton: Number(option.unitsPerCarton),
        cartonsPerContainer: toNumber(option.cartonsPerContainer)
      }))
    })
    editor.value = null
    successMessage.value = 'Đã lưu loại bao bì.'
    await Promise.all([loadSection('packaging-types'), loadPackagingTypes(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu loại bao bì.'
  }
}

async function deletePackagingType(item: AdminPackagingType) {
  if (!window.confirm(`Xóa loại bao bì "${item.code}"?`)) return
  try {
    await adminPackagingTypes.remove(item.id)
    successMessage.value = 'Đã xóa loại bao bì.'
    await Promise.all([loadSection('packaging-types'), loadPackagingTypes(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa loại bao bì.'
  }
}

// ---- Loại vỏ (Lon, Chai PET ...) -----------------------------------------
const packagingKindForm = reactive<PackagingKindEditorForm>({
  id: 0, code: '', name: '', nameEn: '', nameZh: '', unit: '', unitEn: '', unitZh: '', sortOrder: '0'
})

function openNewPackagingKind() {
  Object.assign(packagingKindForm, {
    id: 0, code: '', name: '', nameEn: '', nameZh: '', unit: '', unitEn: '', unitZh: '', sortOrder: '0'
  })
  editor.value = 'packaging-kind'
}

function editPackagingKind(item: AdminPackagingKind) {
  Object.assign(packagingKindForm, {
    id: item.id, code: item.code, name: item.name, nameEn: item.nameEn || '', nameZh: item.nameZh || '',
    unit: item.unit, unitEn: item.unitEn || '', unitZh: item.unitZh || '', sortOrder: String(item.sortOrder ?? 0)
  })
  editor.value = 'packaging-kind'
}

async function savePackagingKind() {
  errorMessage.value = ''
  try {
    await adminPackagingKinds.save(packagingKindForm.id, {
      code: packagingKindForm.code.trim(),
      name: packagingKindForm.name.trim(),
      nameEn: packagingKindForm.nameEn.trim() || null,
      nameZh: packagingKindForm.nameZh.trim() || null,
      unit: packagingKindForm.unit.trim(),
      unitEn: packagingKindForm.unitEn.trim() || null,
      unitZh: packagingKindForm.unitZh.trim() || null,
      sortOrder: packagingKindForm.sortOrder.trim() ? Number(packagingKindForm.sortOrder) : 0
    })
    editor.value = null
    successMessage.value = 'Đã lưu loại vỏ.'
    await Promise.all([loadSection('packaging-kinds'), loadPackagingTypes(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu loại vỏ.'
  }
}

async function deletePackagingKind(item: AdminPackagingKind) {
  if (!window.confirm(`Xóa loại vỏ "${item.name}"?`)) return
  try {
    await adminPackagingKinds.remove(item.id)
    successMessage.value = 'Đã xóa loại vỏ.'
    await Promise.all([loadSection('packaging-kinds'), loadPackagingTypes(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa loại vỏ.'
  }
}

// ---- Chất liệu (thuộc loại vỏ) và kiểu bao bì (thuộc chất liệu) ------------
const packagingNodeLevel = ref<'material' | 'style'>('material')
const packagingNodeForm = reactive<PackagingNodeEditorForm>({
  id: 0, code: '', parentCode: '', name: '', nameEn: '', nameZh: '', sortOrder: '0'
})
/** Tên mục cha theo mã: loại vỏ (cho trang Chất liệu) / "vỏ chất liệu" (cho trang Kiểu). */
const packagingKindNames = computed(() =>
  Object.fromEntries(packagingKinds.value.map((kind) => [kind.code, kind.name])))
const packagingMaterialNames = computed(() => Object.fromEntries(packagingMaterials.value.map((material) =>
  [material.code, `${packagingKindNames.value[material.parentCode] || material.parentCode} ${material.name}`])))
const packagingNodeParentOptions = computed(() => {
  const names = packagingNodeLevel.value === 'material' ? packagingKindNames.value : packagingMaterialNames.value
  return Object.entries(names).map(([code, label]) => ({ code, label }))
})

function openNewPackagingNode(level: 'material' | 'style') {
  packagingNodeLevel.value = level
  Object.assign(packagingNodeForm, { id: 0, code: '', parentCode: '', name: '', nameEn: '', nameZh: '', sortOrder: '0' })
  editor.value = 'packaging-node'
}

function editPackagingNode(level: 'material' | 'style', item: AdminPackagingNode) {
  packagingNodeLevel.value = level
  Object.assign(packagingNodeForm, {
    id: item.id, code: item.code, parentCode: item.parentCode, name: item.name,
    nameEn: item.nameEn || '', nameZh: item.nameZh || '', sortOrder: String(item.sortOrder ?? 0)
  })
  editor.value = 'packaging-node'
}

async function savePackagingNode() {
  errorMessage.value = ''
  const level = packagingNodeLevel.value
  const api = level === 'material' ? adminPackagingMaterials : adminPackagingStyles
  try {
    await api.save(packagingNodeForm.id, {
      code: packagingNodeForm.code.trim(),
      parentCode: packagingNodeForm.parentCode,
      name: packagingNodeForm.name.trim(),
      nameEn: packagingNodeForm.nameEn.trim() || null,
      nameZh: packagingNodeForm.nameZh.trim() || null,
      sortOrder: packagingNodeForm.sortOrder.trim() ? Number(packagingNodeForm.sortOrder) : 0
    })
    editor.value = null
    successMessage.value = level === 'material' ? 'Đã lưu chất liệu.' : 'Đã lưu kiểu bao bì.'
    await loadSection(level === 'material' ? 'packaging-materials' : 'packaging-styles')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu.'
  }
}

async function deletePackagingNode(level: 'material' | 'style', item: AdminPackagingNode) {
  if (!window.confirm(`Xóa ${level === 'material' ? 'chất liệu' : 'kiểu'} "${item.name}"?`)) return
  const api = level === 'material' ? adminPackagingMaterials : adminPackagingStyles
  try {
    await api.remove(item.id)
    successMessage.value = level === 'material' ? 'Đã xóa chất liệu.' : 'Đã xóa kiểu bao bì.'
    await loadSection(level === 'material' ? 'packaging-materials' : 'packaging-styles')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa.'
  }
}

// ---- Nguyên liệu (OEM / ODM ...) và mốc hạn sử dụng ---------------------
const productionModelForm = reactive<ProductionModelEditorForm>({
  id: 0, code: '', name: '', nameEn: '', nameZh: '', sortOrder: '0'
})
const shelfLifeForm = reactive<ShelfLifeOptionEditorForm>({ id: 0, months: '' })

async function loadProductionModelItems() {
  productionModelItems.value = await adminProductionModels.list<AdminProductionModel[]>()
}

async function loadShelfLifeItems() {
  shelfLifeItems.value = await adminShelfLifeOptions.list<AdminShelfLifeOption[]>()
}

function openNewProductionModel() {
  Object.assign(productionModelForm, { id: 0, code: '', name: '', nameEn: '', nameZh: '', sortOrder: '0' })
  editor.value = 'production-model'
}

function editProductionModel(item: AdminProductionModel) {
  Object.assign(productionModelForm, {
    id: item.id, code: item.code, name: item.name, nameEn: item.nameEn || '', nameZh: item.nameZh || '',
    sortOrder: String(item.sortOrder ?? 0)
  })
  editor.value = 'production-model'
}

async function saveProductionModel() {
  errorMessage.value = ''
  try {
    await adminProductionModels.save(productionModelForm.id, {
      code: productionModelForm.code.trim(),
      name: productionModelForm.name.trim(),
      nameEn: productionModelForm.nameEn.trim() || null,
      nameZh: productionModelForm.nameZh.trim() || null,
      sortOrder: productionModelForm.sortOrder.trim() ? Number(productionModelForm.sortOrder) : 0
    })
    editor.value = null
    successMessage.value = 'Đã lưu nguyên liệu.'
    await Promise.all([loadSection('production-models'), loadProductionModels(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu nguyên liệu.'
  }
}

async function deleteProductionModel(item: AdminProductionModel) {
  if (!window.confirm(`Xóa nguyên liệu "${item.name}"?`)) return
  try {
    await adminProductionModels.remove(item.id)
    successMessage.value = 'Đã xóa nguyên liệu.'
    await Promise.all([loadSection('production-models'), loadProductionModels(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa nguyên liệu.'
  }
}

function openNewShelfLife() {
  Object.assign(shelfLifeForm, { id: 0, months: '' })
  editor.value = 'shelf-life'
}

function editShelfLife(item: AdminShelfLifeOption) {
  Object.assign(shelfLifeForm, { id: item.id, months: String(item.months) })
  editor.value = 'shelf-life'
}

async function saveShelfLife() {
  errorMessage.value = ''
  try {
    await adminShelfLifeOptions.save(shelfLifeForm.id, { months: Number(shelfLifeForm.months) })
    editor.value = null
    successMessage.value = 'Đã lưu mốc hạn sử dụng.'
    await loadSection('shelf-life-options')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu mốc hạn sử dụng.'
  }
}

async function deleteShelfLife(item: AdminShelfLifeOption) {
  if (!window.confirm(`Xóa mốc hạn sử dụng ${item.months} tháng?`)) return
  try {
    await adminShelfLifeOptions.remove(item.id)
    successMessage.value = 'Đã xóa mốc hạn sử dụng.'
    await loadSection('shelf-life-options')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa mốc hạn sử dụng.'
  }
}

// ---- Loại nội dung bài viết ----------------------------------------------
const newsContentTypeForm = reactive<NewsContentTypeEditorForm>({
  id: 0, code: '', urlSlug: '', name: '', nameEn: '', nameZh: '', sortOrder: '0'
})

function openNewNewsContentType() {
  Object.assign(newsContentTypeForm, { id: 0, code: '', urlSlug: '', name: '', nameEn: '', nameZh: '', sortOrder: '0' })
  editor.value = 'news-content-type'
}

function editNewsContentType(item: AdminNewsContentType) {
  Object.assign(newsContentTypeForm, {
    id: item.id, code: item.code, urlSlug: item.urlSlug, name: item.name,
    nameEn: item.nameEn || '', nameZh: item.nameZh || '', sortOrder: String(item.sortOrder ?? 0)
  })
  editor.value = 'news-content-type'
}

async function saveNewsContentType() {
  errorMessage.value = ''
  try {
    await adminNewsContentTypes.save(newsContentTypeForm.id, {
      code: newsContentTypeForm.code.trim(),
      urlSlug: newsContentTypeForm.urlSlug.trim(),
      name: newsContentTypeForm.name.trim(),
      nameEn: newsContentTypeForm.nameEn.trim() || null,
      nameZh: newsContentTypeForm.nameZh.trim() || null,
      sortOrder: newsContentTypeForm.sortOrder.trim() ? Number(newsContentTypeForm.sortOrder) : 0
    })
    editor.value = null
    successMessage.value = 'Đã lưu loại nội dung.'
    await Promise.all([loadSection('news-content-types'), loadNewsContentTypes(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu loại nội dung.'
  }
}

async function deleteNewsContentType(item: AdminNewsContentType) {
  if (!window.confirm(`Xóa loại nội dung "${item.name}"?`)) return
  try {
    await adminNewsContentTypes.remove(item.id)
    successMessage.value = 'Đã xóa loại nội dung.'
    await Promise.all([loadSection('news-content-types'), loadNewsContentTypes(true)])
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể xóa loại nội dung.'
  }
}

function resetArticleForm() {
  Object.assign(articleForm, {
    id: 0, title: '', titleEn: '', titleZh: '', slug: '',
    summary: '', summaryEn: '', summaryZh: '', content: '',
    contentEn: '', contentZh: '', imageUrl: '', videoUrl: '',
    seoTitle: '', seoTitleEn: '', seoTitleZh: '',
    seoDescription: '', seoDescriptionEn: '', seoDescriptionZh: '',
    newsCategoryId: '',
    eventType: newsContentTypes.value[0]?.code || 'NEWS', status: 'DRAFT', featured: false
  })
}

// ---- Trang tạo / sửa bài viết theo URL: /admin/news/new, /admin/news/{slug} ----
const articleRouteSlug = computed(() => {
  const match = /^\/admin\/news\/([^/]+)\/?$/.exec(route.path)
  return match ? decodeURIComponent(match[1]) : ''
})

function openNewArticle() {
  void router.push('/admin/news/new')
}

function editArticle(item: Article) {
  void router.push(`/admin/news/${encodeURIComponent(item.slug)}`)
}

/** Thanh bên: đang ở trang sửa bài mà bấm "Bài viết" thì quay về danh sách. */
function openSectionFromSidebar(section: Section) {
  if (section === 'news' && articleRouteSlug.value) {
    void router.push('/admin/news')
    return
  }
  void loadSection(section)
}

function closeArticleEditor() {
  void router.push('/admin/news')
}

/** Mở / đóng trang sửa bài theo URL hiện tại. */
async function syncArticleRoute() {
  const slug = articleRouteSlug.value
  if (!slug) {
    if (editor.value === 'article') editor.value = null
    return
  }
  if (slug === 'new') {
    errorMessage.value = ''
    resetArticleForm()
    editor.value = 'article'
    return
  }
  if (editor.value === 'article' && articleForm.id && articleForm.slug === slug) return
  editor.value = null
  try {
    const item = articles.value.find((article) => article.slug === slug)
      ?? await adminNews.getBySlug<Article>(slug)
    errorMessage.value = ''
    fillArticleForm(item)
    editor.value = 'article'
  } catch {
    errorMessage.value = `Không tìm thấy bài viết "${slug}". Có thể slug đã đổi hoặc bài đã bị xóa.`
    void router.replace('/admin/news')
  }
}

function fillArticleForm(item: Article) {
  Object.assign(articleForm, {
    id: item.id, title: item.title, titleEn: item.titleEn || '',
    titleZh: item.titleZh || '', slug: item.slug,
    summary: item.summary || '', summaryEn: item.summaryEn || '',
    summaryZh: item.summaryZh || '', content: item.content,
    contentEn: item.contentEn || '', contentZh: item.contentZh || '',
    imageUrl: item.imageUrl || '', videoUrl: item.videoUrl || '',
    seoTitle: item.seoTitle || '', seoTitleEn: item.seoTitleEn || '',
    seoTitleZh: item.seoTitleZh || '',
    seoDescription: item.seoDescription || '', seoDescriptionEn: item.seoDescriptionEn || '',
    seoDescriptionZh: item.seoDescriptionZh || '',
    newsCategoryId: item.newsCategoryId == null ? '' : String(item.newsCategoryId),
    eventType: item.eventType, status: item.status, featured: item.featured
  })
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
      titleZh: articleForm.titleZh.trim() || null,
      slug: articleForm.slug.trim(),
      summary: articleForm.summary.trim() || null,
      summaryEn: articleForm.summaryEn.trim() || null,
      summaryZh: articleForm.summaryZh.trim() || null,
      content: articleForm.content.trim(),
      contentEn: articleForm.contentEn.trim() || null,
      contentZh: articleForm.contentZh.trim() || null,
      imageUrl: articleForm.imageUrl.trim() || null,
      videoUrl: articleForm.videoUrl.trim() || null,
      seoTitle: articleForm.seoTitle.trim() || null,
      seoTitleEn: articleForm.seoTitleEn.trim() || null,
      seoTitleZh: articleForm.seoTitleZh.trim() || null,
      seoDescription: articleForm.seoDescription.trim() || null,
      seoDescriptionEn: articleForm.seoDescriptionEn.trim() || null,
      seoDescriptionZh: articleForm.seoDescriptionZh.trim() || null,
      newsCategoryId: articleForm.newsCategoryId ? Number(articleForm.newsCategoryId) : null,
      eventType: articleForm.eventType,
      status: articleForm.status,
      featured: articleForm.featured
    }
    await adminNews.save(articleForm.id, body)
    editor.value = null
    await router.push('/admin/news')
    await loadSection('news')
    successMessage.value = 'Đã lưu bài viết.'
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu bài viết.'
  }
}

async function deleteArticle(item: Article) {
  if (!window.confirm(`Lưu trữ bài viết "${item.title}"?`)) return
  try {
    await adminNews.remove(item.id)
    successMessage.value = 'Đã lưu trữ bài viết.'
    await loadSection('news')
  } catch (error) {
    errorMessage.value = error instanceof Error ? error.message : 'Không thể lưu trữ bài viết.'
  }
}

function resetRecruitmentForm() {
  Object.assign(recruitmentForm, {
    id: 0, positionCode: '', positionName: '', positionNameEn: '', positionNameZh: '',
    department: '',
    location: '', employmentType: 'FULL_TIME', quantity: '1', requirements: '',
    requirementsEn: '', requirementsZh: '',
    benefits: '', benefitsEn: '', benefitsZh: '', salaryMin: '', salaryMax: '',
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
    positionNameEn: item.positionNameEn || '', positionNameZh: item.positionNameZh || '',
    department: item.department || '',
    location: item.location || '', employmentType: item.employmentType,
    quantity: String(item.quantity), requirements: item.requirements,
    requirementsEn: item.requirementsEn || '', requirementsZh: item.requirementsZh || '',
    benefits: item.benefits,
    benefitsEn: item.benefitsEn || '', benefitsZh: item.benefitsZh || '',
    salaryMin: item.salaryMin == null ? '' : String(item.salaryMin),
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
      positionNameZh: recruitmentForm.positionNameZh.trim() || null,
      department: recruitmentForm.department.trim() || null,
      location: recruitmentForm.location.trim() || null,
      employmentType: recruitmentForm.employmentType,
      quantity: Number(recruitmentForm.quantity),
      requirements: recruitmentForm.requirements.trim(),
      requirementsEn: recruitmentForm.requirementsEn.trim() || null,
      requirementsZh: recruitmentForm.requirementsZh.trim() || null,
      benefits: recruitmentForm.benefits.trim(),
      benefitsEn: recruitmentForm.benefitsEn.trim() || null,
      benefitsZh: recruitmentForm.benefitsZh.trim() || null,
      salaryMin: recruitmentForm.salaryMin ? Number(recruitmentForm.salaryMin) : null,
      salaryMax: recruitmentForm.salaryMax ? Number(recruitmentForm.salaryMax) : null,
      deadline: recruitmentForm.deadline || null,
      status: recruitmentForm.status
    }
    await adminRecruitments.save(recruitmentForm.id, body)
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
    await adminRecruitments.close(item.id)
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
    await adminApplications.review(applicationForm.id, {
      status: applicationForm.status,
      internalNote: applicationForm.internalNote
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
    await adminContacts.review(contactForm.id, {
      status: contactForm.status,
      responseNote: contactForm.responseNote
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
    const response = await adminApplications.getCv(applicant.id)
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
    const response = await adminApplications.getCv(applicant.id, controller.signal)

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
  void loadSectionFromRoute()
})

function sectionFromRoute(path: string): Section {
  if (path === '/admin/dashboard') return 'overview'
  if (path === '/admin/catelogyproduct') return 'product-categories'
  if (path === '/admin/certifications') return 'certifications'
  if (path === '/admin/packaging-types') return 'packaging-types'
  if (path === '/admin/packaging-kinds') return 'packaging-kinds'
  if (path === '/admin/packaging-materials') return 'packaging-materials'
  if (path === '/admin/packaging-styles') return 'packaging-styles'
  if (path === '/admin/production-models') return 'production-models'
  if (path === '/admin/shelf-life-options') return 'shelf-life-options'
  if (path === '/admin/news-categories') return 'news-categories'
  if (path === '/admin/news-content-types') return 'news-content-types'
  if (path === '/admin/news' || path.startsWith('/admin/news/')) return 'news'
  if (path === '/admin/recruitments') return 'recruitments'
  if (path === '/admin/applications') return 'applications'
  if (path === '/admin/contacts') return 'contacts'
  return 'products'
}

async function loadSectionFromRoute() {
  await loadSection(sectionFromRoute(route.path))
  await syncArticleRoute()
}

watch(() => route.path, async (path, previousPath) => {
  if (!token.value) return
  const section = sectionFromRoute(path)
  // Qua lại giữa danh sách bài viết và trang sửa bài: không tải lại danh sách
  const withinNews = section === 'news' && sectionFromRoute(previousPath || '') === 'news'
  if (!withinNews || activeSection.value !== section) await loadSection(section)
  await syncArticleRoute()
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

  <div v-else class="admin-shell" :class="{ 'sidebar-collapsed': sidebarCollapsed }">
    <aside class="admin-sidebar">
      <button type="button" class="sidebar-brand"
        :aria-label="sidebarCollapsed ? 'Mở rộng thanh điều hướng' : 'Thu gọn thanh điều hướng'"
        :title="sidebarCollapsed ? 'Mở rộng' : 'Thu gọn'" @click="toggleSidebar">
        <span class="brand-mark small"><img :src="CGlogo" alt="Châu Giang Food"></span>
        <span><strong>CHÂU GIANG</strong><small>ADMIN CONSOLE</small></span>
      </button>
      <nav class="admin-nav" aria-label="Điều hướng quản trị">
        <div v-for="group in navGroups" :key="group.label || 'main'" class="nav-group"
          role="group" :aria-label="group.label || 'Tổng quan'">
          <p v-if="group.label" class="nav-caption">{{ group.label }}</p>
          <button v-for="section in group.sections" :key="section" type="button"
            :class="{ active: activeSection === section }" :title="sectionLabels[section]"
            @click="openSectionFromSidebar(section)">
            <span class="nav-icon" aria-hidden="true">{{ sectionIcons[section] }}</span>
            <span class="nav-label">{{ sectionLabels[section] }}</span>
            <span v-if="section === 'applications' && report?.newApplications" class="nav-count">
              {{ report.newApplications }}
            </span>
            <span v-if="section === 'contacts' && report?.unansweredContacts" class="nav-count">
              {{ report.unansweredContacts }}
            </span>
          </button>
        </div>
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
          <p class="topbar-description">{{ sectionDescriptions[activeSection] }}</p>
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
        :max-monthly-activity="maxMonthlyActivity" :applicants="applicants"
        :contacts="contacts" :articles="articles" :recruitments="recruitments" :products="products"
        @refresh="loadSection('overview')" @navigate="openDashboardSection" />
      <AdminProductsPage v-else-if="activeSection === 'products'" :items="products"
        :category-options="productCategoryOptions" :selected-category-id="productCategoryFilter" :loading="loading"
        :total-elements="totalElements" :current-page="currentPage" :total-pages="totalPages" @add="openNewProduct"
        @edit="editProduct" @delete="deleteProduct" @refresh="loadSection('products')"
        @page-change="loadSection('products', $event)" @category-change="filterProductsByCategory" />
      <AdminCategoriesPage v-else-if="activeSection === 'product-categories'"
        :items="productCategories" kind="product" :loading="loading"
        @add="openNewCategory('product')" @edit="editCategory('product', $event)"
        @delete="deleteCategory('product', $event)" @refresh="loadSection('product-categories')" />
      <AdminCertificationsPage v-else-if="activeSection === 'certifications'" :items="certifications"
        :loading="loading" @add="openNewCertification" @edit="editCertification"
        @delete="deleteCertification" @refresh="loadSection('certifications')" />
      <AdminPackagingTypesPage v-else-if="activeSection === 'packaging-types'" :items="packagingTypeItems"
        :loading="loading" @add="openNewPackagingType" @edit="editPackagingType"
        @delete="deletePackagingType" @refresh="loadSection('packaging-types')" />
      <AdminPackagingKindsPage v-else-if="activeSection === 'packaging-kinds'" :items="packagingKindItems"
        :loading="loading" @add="openNewPackagingKind" @edit="editPackagingKind"
        @delete="deletePackagingKind" @refresh="loadSection('packaging-kinds')" />
      <AdminPackagingNodesPage v-else-if="activeSection === 'packaging-materials'" level="material"
        :items="packagingMaterialItems" :parent-names="packagingKindNames" :loading="loading"
        @add="openNewPackagingNode('material')" @edit="editPackagingNode('material', $event)"
        @delete="deletePackagingNode('material', $event)" @refresh="loadSection('packaging-materials')" />
      <AdminPackagingNodesPage v-else-if="activeSection === 'packaging-styles'" level="style"
        :items="packagingStyleItems" :parent-names="packagingMaterialNames" :loading="loading"
        @add="openNewPackagingNode('style')" @edit="editPackagingNode('style', $event)"
        @delete="deletePackagingNode('style', $event)" @refresh="loadSection('packaging-styles')" />
      <AdminProductionModelsPage v-else-if="activeSection === 'production-models'" :items="productionModelItems"
        :loading="loading" @add="openNewProductionModel" @edit="editProductionModel"
        @delete="deleteProductionModel" @refresh="loadSection('production-models')" />
      <AdminShelfLifeOptionsPage v-else-if="activeSection === 'shelf-life-options'" :items="shelfLifeItems"
        :loading="loading" @add="openNewShelfLife" @edit="editShelfLife"
        @delete="deleteShelfLife" @refresh="loadSection('shelf-life-options')" />
      <template v-else-if="activeSection === 'news' && articleRouteSlug">
        <AdminArticleEditorModal v-if="editor === 'article'" v-model:form="articleForm" as-page
          :category-options="newsCategories" :upload-cropped-image="uploadCroppedArticleImage"
          @close="closeArticleEditor" @save="saveArticle"
          @upload-image="uploadAdminImage($event, 'news')" />
        <div v-else class="loading-state">Đang tải bài viết...</div>
      </template>
      <AdminNewsPage v-else-if="activeSection === 'news'" :items="articles" :loading="loading"
        :total-elements="totalElements" :current-page="currentPage" :total-pages="totalPages" @add="openNewArticle"
        @edit="editArticle" @archive="deleteArticle" @refresh="loadSection('news')"
        @page-change="loadSection('news', $event)" />
      <AdminCategoriesPage v-else-if="activeSection === 'news-categories'"
        :items="newsCategories" kind="news" :loading="loading"
        @add="openNewCategory('news')" @edit="editCategory('news', $event)"
        @delete="deleteCategory('news', $event)" @refresh="loadSection('news-categories')" />
      <AdminNewsContentTypesPage v-else-if="activeSection === 'news-content-types'" :items="newsContentTypeItems"
        :loading="loading" @add="openNewNewsContentType" @edit="editNewsContentType"
        @delete="deleteNewsContentType" @refresh="loadSection('news-content-types')" />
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
      :category-options="productCategoryOptions" :certification-options="certifications"
      :production-model-options="productionModelItems" :shelf-life-options="shelfLifeItems"
      @close="editor = null" @save="saveProduct"
      @upload-image="uploadAdminImage($event, 'products')"
      @upload-additional-images="uploadAdditionalProductImages"
      @upload-safety-certificate-images="uploadSafetyCertificateImages" />
    <AdminCategoryEditorModal v-else-if="editor === 'category'" :form="categoryForm"
      :kind="categoryEditorKind" :image-uploading="categoryImageUploading"
      @close="editor = null" @save="saveCategory"
      @upload-image="uploadAdminImage($event, 'categories')" />
    <AdminCertificationEditorModal v-else-if="editor === 'certification'" v-model:form="certificationForm"
      :image-uploading="certificationImageUploading" @close="editor = null" @save="saveCertification"
      @upload-image="uploadAdminImage($event, 'certifications')" />
    <AdminPackagingTypeEditorModal v-else-if="editor === 'packaging-type'" v-model:form="packagingTypeForm"
      @close="editor = null" @save="savePackagingType" />
    <AdminPackagingKindEditorModal v-else-if="editor === 'packaging-kind'" v-model:form="packagingKindForm"
      @close="editor = null" @save="savePackagingKind" />
    <AdminPackagingNodeEditorModal v-else-if="editor === 'packaging-node'" v-model:form="packagingNodeForm"
      :level="packagingNodeLevel" :parent-options="packagingNodeParentOptions"
      @close="editor = null" @save="savePackagingNode" />
    <AdminProductionModelEditorModal v-else-if="editor === 'production-model'" v-model:form="productionModelForm"
      @close="editor = null" @save="saveProductionModel" />
    <AdminShelfLifeOptionEditorModal v-else-if="editor === 'shelf-life'" v-model:form="shelfLifeForm"
      @close="editor = null" @save="saveShelfLife" />
    <AdminNewsContentTypeEditorModal v-else-if="editor === 'news-content-type'" v-model:form="newsContentTypeForm"
      @close="editor = null" @save="saveNewsContentType" />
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
  height: 100%;
  padding: 24px 15px 18px;
  background: #10251a;
  color: #d8e6dc;
}

.sidebar-brand {
  display: flex;
  align-items: center;
  gap: 11px;
  width: 100%;
  padding: 0 7px 27px;
  border: 0;
  background: transparent;
  color: #fff;
  text-decoration: none;
  font: inherit;
  text-align: left;
  cursor: pointer;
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

  .nav-group {
    display: contents;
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

/* Refined admin workspace */
:global(body) {
  background: #f3f5f2;
  font-family: Inter, "Segoe UI", Arial, sans-serif;
}

.admin-login {
  background:
    radial-gradient(circle at 18% 18%, rgba(153, 206, 138, .22), transparent 28rem),
    linear-gradient(135deg, #edf3eb 0%, #dfe9df 55%, #edf2eb 100%);
}

.login-card {
  position: relative;
  overflow: hidden;
  width: min(100%, 420px);
  border: 1px solid rgba(255, 255, 255, .8);
  border-radius: 24px;
  background: rgba(255, 255, 255, .94);
  box-shadow: 0 30px 90px rgba(27, 62, 40, .16);
  backdrop-filter: blur(14px);
}

.login-card::before {
  content: "";
  position: absolute;
  inset: 0 0 auto;
  height: 5px;
  background: linear-gradient(90deg, #69a84d, #08733c);
}

.admin-shell {
  grid-template-columns: 264px minmax(0, 1fr);
  transition: grid-template-columns .22s ease;
  background:
    radial-gradient(circle at 92% 8%, rgba(213, 229, 210, .42), transparent 20rem),
    #f4f6f3;
}

.admin-sidebar {
  position: fixed;
  z-index: 40;
  left: 0;
  top: 0;
  width: 264px;
  height: 100vh;
  overflow-y: auto;
  padding: 22px 16px 16px;
  border-right: 1px solid rgba(255, 255, 255, .06);
  background:
    linear-gradient(180deg, rgba(20, 49, 34, .98), rgba(12, 34, 23, 1)),
    #10251a;
  box-shadow: 12px 0 35px rgba(21, 52, 34, .05);
  transition: width .22s ease, padding .22s ease;
}

.sidebar-brand {
  margin: 0 3px 22px;
  padding: 5px 7px 20px;
  border-bottom: 1px solid rgba(202, 221, 208, .1);
}

.brand-mark.small {
  width: 44px;
  height: 44px;
  border: 1px solid rgba(255, 255, 255, .22);
  background: #fff;
  box-shadow: 0 8px 20px rgba(0, 0, 0, .12);
}

.sidebar-brand strong {
  font-size: 13px;
  letter-spacing: .12em;
}

.nav-caption {
  margin: 0 0 8px;
  padding-inline: 14px;
  color: #86a091;
  font-size: 8px;
}

.admin-nav {
  gap: 14px;
}

.nav-group {
  display: grid;
  gap: 4px;
}

.nav-group .nav-caption {
  margin: 0 0 2px;
}

.admin-shell.sidebar-collapsed .nav-group + .nav-group {
  padding-top: 10px;
  border-top: 1px solid rgba(202, 221, 208, .1);
}

.admin-shell.sidebar-collapsed .nav-group {
  justify-items: center;
}

.admin-nav button {
  min-height: 46px;
  padding: 7px 9px;
  border: 1px solid transparent;
  border-radius: 12px;
  color: #b1c2b6;
  font-size: 12px;
  transition: border-color .18s ease, background .18s ease, color .18s ease, transform .18s ease;
}

.admin-nav button:hover {
  border-color: rgba(197, 223, 205, .08);
  background: rgba(255, 255, 255, .055);
  color: #fff;
  transform: translateX(2px);
}

.admin-nav button.active {
  border-color: rgba(180, 220, 188, .12);
  background: linear-gradient(90deg, rgba(121, 180, 105, .24), rgba(255, 255, 255, .07));
  color: #fff;
  box-shadow: inset 3px 0 0 #91c86f;
}

.nav-icon {
  display: grid;
  flex: 0 0 30px;
  width: 30px;
  height: 30px;
  place-items: center;
  border-radius: 9px;
  background: rgba(255, 255, 255, .07);
  color: #b7cbbd;
  font-size: 18px;
  font-weight: 800;
}

.admin-nav button.active .nav-icon {
  background: #a0cf7f;
  color: #173923;
  box-shadow: 0 5px 14px rgba(120, 180, 101, .18);
}

.nav-dot {
  display: none;
}

.nav-count {
  min-width: 20px;
  padding: 3px 6px;
  background: #b9dba7;
  color: #153b24;
  text-align: center;
  font-size: 9px;
}

.sidebar-bottom {
  margin: 12px 4px 0;
  padding: 12px 8px 0;
  border-top-color: rgba(202, 221, 208, .1);
}

.admin-main {
  grid-column: 2;
  padding: 0 38px 44px;
}

.topbar {
  min-height: 116px;
  margin-bottom: 28px;
  border-bottom: 1px solid #dde5dd;
}

.topbar h1 {
  color: #173522;
  font-size: 29px;
  letter-spacing: -.045em;
}

.topbar-description {
  margin: 6px 0 0;
  color: #819087;
  font-size: 12px;
}

.topbar-right {
  padding: 7px 8px 7px 12px;
  border: 1px solid #e2e8e1;
  border-radius: 999px;
  background: rgba(255, 255, 255, .72);
}

.admin-shell.sidebar-collapsed {
  grid-template-columns: 76px minmax(0, 1fr);
}

.admin-shell.sidebar-collapsed .admin-sidebar {
  width: 76px;
  padding-inline: 10px;
}

.admin-shell.sidebar-collapsed .sidebar-brand {
  justify-content: center;
  margin-inline: 0;
  padding-inline: 0;
}

.admin-shell.sidebar-collapsed .sidebar-brand > span:last-child,
.admin-shell.sidebar-collapsed .nav-caption,
.admin-shell.sidebar-collapsed .nav-label,
.admin-shell.sidebar-collapsed .nav-count,
.admin-shell.sidebar-collapsed .sidebar-bottom {
  display: none;
}

.admin-shell.sidebar-collapsed .admin-nav {
  justify-items: center;
}

.admin-shell.sidebar-collapsed .admin-nav button {
  justify-content: center;
  width: 48px;
  padding-inline: 9px;
}

.user-avatar {
  width: 36px;
  height: 36px;
  background: #dceadb;
  color: #25643a;
}

.section-content,
.admin-main {
  --admin-green: #08733c;
}

.stat-grid {
  gap: 16px;
}

.stat-card,
.report-panel,
.table-panel {
  border: 1px solid #e4eae3;
  border-radius: 18px;
  background: rgba(255, 255, 255, .94);
  box-shadow: 0 10px 30px rgba(34, 66, 43, .045);
}

.stat-card {
  position: relative;
  min-height: 132px;
  padding: 19px;
  overflow: hidden;
  transition: transform .18s ease, box-shadow .18s ease;
}

.stat-card::after {
  content: "";
  position: absolute;
  right: -18px;
  bottom: -24px;
  width: 76px;
  height: 76px;
  border-radius: 50%;
  background: rgba(126, 170, 111, .07);
}

.stat-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 14px 34px rgba(34, 66, 43, .08);
}

.stat-icon {
  width: 42px;
  height: 42px;
  flex-basis: 42px;
  border-radius: 13px;
  font-size: 10px;
}

.stat-card p {
  color: #718078;
  font-size: 11px;
  font-weight: 700;
}

.stat-card strong {
  margin-top: 7px;
  color: #183a27;
  font-size: 29px;
  letter-spacing: -.04em;
}

.stat-card small {
  color: #929f96;
  font-size: 10px;
}

.report-panel {
  margin-top: 18px;
  padding: 24px;
}

.panel-heading h2 {
  font-size: 17px;
  letter-spacing: -.02em;
}

.panel-heading p {
  font-size: 11px;
}

.table-toolbar {
  margin-bottom: 14px;
}

.search-box {
  height: 44px;
  border-radius: 12px;
  border-color: #dde6de;
  box-shadow: 0 5px 16px rgba(34, 66, 43, .025);
}

.search-box input {
  height: 42px;
  font-size: 13px;
}

.admin-shell .primary-button,
.admin-shell .secondary-button {
  min-height: 44px;
  border-radius: 12px;
  font-size: 12px;
}

.admin-shell .primary-button {
  border: 0;
  background: linear-gradient(135deg, #16844c, #08733c);
  box-shadow: 0 8px 18px rgba(8, 115, 60, .14);
}

.table-panel {
  overflow: hidden;
  border-radius: 16px;
}

.table-panel table {
  font-size: 12px;
}

.table-panel th {
  height: 44px;
  background: #f7f9f6;
  color: #87948c;
  font-size: 9px;
  letter-spacing: .08em;
}

.table-panel td {
  height: 64px;
  border-bottom-color: #edf1ec;
  color: #526259;
}

.table-panel tbody tr {
  transition: background .15s ease;
}

.table-panel tbody tr:hover {
  background: #fafcf9;
}

.item-cell strong,
.text-cell strong {
  color: #263d30;
  font-size: 12px;
}

.status-pill {
  border: 1px solid transparent;
  padding: 5px 9px;
  font-size: 10px;
}

.actions button,
.table-link {
  min-height: 32px;
  padding: 4px 8px;
  border-radius: 8px;
  background: #eff5f0;
  color: #24643e;
  font-size: 11px;
}

.actions .danger-text {
  background: #fff1ef;
  color: #a54b42;
}

.editor-modal,
.detail-modal,
.cv-preview-modal {
  border: 1px solid rgba(255, 255, 255, .7);
  border-radius: 20px;
  box-shadow: 0 30px 100px rgba(20, 49, 31, .28);
}

.modal-backdrop,
.position-detail-backdrop,
.cv-preview-backdrop {
  background: rgba(12, 31, 21, .56);
  backdrop-filter: blur(7px);
}

@media (max-width: 800px) {
  .admin-shell {
    grid-template-columns: 1fr;
  }

  .admin-sidebar {
    position: static;
    width: 100%;
    height: auto;
    height: auto;
    padding: 10px;
  }

  .admin-shell.sidebar-collapsed {
    grid-template-columns: 1fr;
  }

  .admin-shell.sidebar-collapsed .admin-sidebar {
    width: 100%;
  }

  .sidebar-brand {
    display: none;
  }

  .admin-nav {
    width: 100%;
    gap: 4px;
  }

  /* Trên mobile thanh điều hướng cuộn ngang: bỏ khung nhóm, giữ các nút liền nhau */
  .nav-group,
  .admin-shell.sidebar-collapsed .nav-group {
    display: contents;
  }

  .admin-nav button {
    min-height: 42px;
    border-radius: 10px;
  }

  .admin-nav button.active {
    box-shadow: inset 0 -2px 0 #91c86f;
  }

  .nav-icon {
    flex-basis: 28px;
    width: 28px;
    height: 28px;
  }

  .admin-main {
    padding: 0 16px 32px;
  }

  .topbar {
    min-height: 96px;
    margin-bottom: 20px;
  }

  .topbar h1 {
    font-size: 24px;
  }

  .topbar-description {
    font-size: 11px;
  }

  .topbar-right {
    border: 0;
  }

  .stat-card {
    min-height: 112px;
  }
}

@media (max-width: 520px) {
  .nav-label {
    display: none;
  }

  .admin-nav button {
    width: 42px;
    justify-content: center;
  }

  .nav-count {
    position: absolute;
  }

  .topbar-description,
  .topbar-right {
    display: none;
  }

  .topbar {
    min-height: 82px;
  }

  .stat-card {
    min-height: 104px;
  }
}
</style>
