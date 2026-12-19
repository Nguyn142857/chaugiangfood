export type Section =
  | 'overview'
  | 'products'
  | 'product-categories'
  | 'certifications'
  | 'packaging-types'
  | 'packaging-kinds'
  | 'packaging-materials'
  | 'packaging-styles'
  | 'production-models'
  | 'shelf-life-options'
  | 'news'
  | 'news-categories'
  | 'news-content-types'
  | 'recruitments'
  | 'applications'
  | 'contacts'
export type ProductStatus = 'DRAFT' | 'ACTIVE' | 'INACTIVE' | 'OUT_OF_STOCK'
export type NewsStatus = 'DRAFT' | 'PUBLISHED' | 'ARCHIVED'
export type RecruitmentStatus = 'DRAFT' | 'OPEN' | 'CLOSED'
export type ApplicationStatus = 'NEW' | 'REVIEWING' | 'INTERVIEW' | 'ACCEPTED' | 'REJECTED' | 'WITHDRAWN'
export type ContactStatus = 'UNANSWERED' | 'PROCESSING' | 'ANSWERED' | 'CLOSED'

export interface ProductCategory {
  categoryId: number
  categoryName?: string
  categoryNameEn?: string
  categoryNameZh?: string
  isPrimary: boolean
}

export interface ProductCategoryOption {
  id: number
  name: string
  nameEn?: string
  nameZh?: string
}

/** Một chứng nhận trong thư viện chứng nhận. */
export interface AdminCertification {
  id: number
  certCode: string
  certName: string
  issuedBy?: string | null
  certificateNumber?: string | null
  issuedDate?: string | null
  validUntil?: string | null
  certificateUrl?: string | null
  notes?: string | null
  productCount: number
}

export interface AdminCategory {
  id: number
  name: string
  nameEn?: string
  nameZh?: string
  slug: string
  description?: string
  descriptionEn?: string
  descriptionZh?: string
  imageUrl?: string
  sortOrder: number
  active: boolean
}

export interface Product {
  id: number
  sku: string
  name: string
  nameEn?: string
  nameZh?: string
  slug: string
  shortDescription?: string
  shortDescriptionEn?: string
  shortDescriptionZh?: string
  description?: string
  descriptionEn?: string
  descriptionZh?: string
  volume?: string
  packingSpecification?: string
  packingSpecificationEn?: string
  packingSpecificationZh?: string
  safetyCertificate?: string
  sellingPoints?: string
  sellingPointsEn?: string
  sellingPointsZh?: string
  packagingType?: string | null
  productionModel?: string | null
  shelfLifeMonths?: number | null
  moq?: string
  thumbnailUrl?: string
  productSafetyCertificate?: string
  safetyCertificateImageUrls?: string[]
  certifications?: { id: number, name: string, imageUrl?: string | null }[]
  additionalImageUrls?: string[]
  isFeatured: boolean
  status: ProductStatus
  categories?: ProductCategory[]
}

export interface Article {
  id: number
  title: string
  titleEn?: string
  titleZh?: string
  slug: string
  summary?: string
  summaryEn?: string
  summaryZh?: string
  content: string
  contentEn?: string
  contentZh?: string
  imageUrl?: string
  videoUrl?: string
  seoTitle?: string
  seoTitleEn?: string
  seoTitleZh?: string
  seoDescription?: string
  seoDescriptionEn?: string
  seoDescriptionZh?: string
  newsCategoryId?: number
  /** Mã loại nội dung (VD NEWS, EVENT) */
  eventType: string
  status: NewsStatus
  featured: boolean
}

export interface Recruitment {
  id: number
  positionCode: string
  positionName: string
  positionNameEn?: string
  positionNameZh?: string
  department?: string
  location?: string
  employmentType: 'FULL_TIME' | 'PART_TIME' | 'CONTRACT' | 'INTERN'
  quantity: number
  requirements: string
  requirementsEn?: string
  requirementsZh?: string
  benefits: string
  benefitsEn?: string
  benefitsZh?: string
  salaryMin?: number
  salaryMax?: number
  deadline?: string
  status: RecruitmentStatus
}

export interface Applicant {
  id: number
  recruitmentId: number
  fullName: string
  email: string
  phone: string
  coverLetter?: string
  hasCv: boolean
  status: ApplicationStatus
  internalNote?: string
  appliedAt: string
  reviewedAt?: string
}

export interface Contact {
  id: number
  fullName: string
  phone: string
  email?: string
  subject?: string
  supportInfo: string
  sourcePage?: string
  status: ContactStatus
  responseNote?: string
  sentAt: string
  respondedAt?: string
}

export interface Report {
  products: number
  activeProducts: number
  publishedArticles: number
  openPositions: number
  newApplications: number
  unansweredContacts: number
  applicationsLast30Days: number
  contactsLast30Days: number
  monthlyActivity: Array<{ month: string; applications: number; contacts: number }>
}

/** Loại lon / chai trong admin (kèm số sản phẩm đang dùng). */
export interface AdminPackagingType {
  id: number
  code: string
  /** Mã loại vỏ (VD can, bottle), suy ra từ chất liệu */
  kind: string
  /** Mã chất liệu (VD aluminium, pet) */
  material: string
  sizeMl: number
  /** Mã kiểu (VD sleek), null nếu không có kiểu */
  style?: string | null
  containerFeet?: 20 | 40 | null
  sortOrder: number
  options: { unitsPerCarton: number, cartonsPerContainer?: number | null }[]
  productCount: number
}

/** Nguyên liệu / mô hình sản xuất (OEM, ODM ...) kèm số sản phẩm đang dùng. */
export interface AdminProductionModel {
  id: number
  code: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  sortOrder: number
  productCount: number
}

/** Một mốc hạn sử dụng (số tháng) kèm số sản phẩm đang dùng. */
export interface AdminShelfLifeOption {
  id: number
  months: number
  productCount: number
}

/** Loại nội dung bài viết kèm số bài đang dùng. */
export interface AdminNewsContentType {
  id: number
  code: string
  urlSlug: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  sortOrder: number
  articleCount: number
}

/** Loại vỏ (Lon, Chai PET ...) kèm số loại bao bì đang dùng. */
export interface AdminPackagingKind {
  id: number
  code: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  unit: string
  unitEn?: string | null
  unitZh?: string | null
  sortOrder: number
  materialCount: number
}

/** Chất liệu (parentCode = mã loại vỏ) hoặc kiểu bao bì (parentCode = mã chất liệu). */
export interface AdminPackagingNode {
  id: number
  code: string
  parentCode: string
  name: string
  nameEn?: string | null
  nameZh?: string | null
  sortOrder: number
  /** Số kiểu của chất liệu (với kiểu luôn 0) */
  childCount: number
  packagingTypeCount: number
}
