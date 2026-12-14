export type Section =
  | 'overview'
  | 'products'
  | 'product-categories'
  | 'news'
  | 'news-categories'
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
  isPrimary: boolean
}

export interface ProductCategoryOption {
  id: number
  name: string
  nameEn?: string
}

export interface AdminCategory {
  id: number
  name: string
  nameEn?: string
  slug: string
  description?: string
  descriptionEn?: string
  imageUrl?: string
  sortOrder: number
  active: boolean
}

export interface Product {
  id: number
  sku: string
  name: string
  nameEn?: string
  slug: string
  shortDescription?: string
  shortDescriptionEn?: string
  description?: string
  descriptionEn?: string
  manufacturer?: string
  rawMaterials?: string
  rawMaterialsEn?: string
  volume?: string
  packingSpecification?: string
  safetyCertificate?: string
  placeOfOrigin?: string
  shelfLife?: string
  salesLocations?: string
  sellingPoints?: string
  sellingPointsEn?: string
  paymentTerms?: string
  moq?: string
  thumbnailUrl?: string
  productSafetyCertificate?: string
  additionalImageUrls?: string[]
  isFeatured: boolean
  status: ProductStatus
  categories?: ProductCategory[]
}

export interface Article {
  id: number
  title: string
  titleEn?: string
  slug: string
  summary?: string
  summaryEn?: string
  content: string
  contentEn?: string
  imageUrl?: string
  videoUrl?: string
  newsCategoryId?: number
  eventType: 'NEWS' | 'EVENT'
  status: NewsStatus
  featured: boolean
}

export interface Recruitment {
  id: number
  positionCode: string
  positionName: string
  positionNameEn?: string
  department?: string
  location?: string
  employmentType: 'FULL_TIME' | 'PART_TIME' | 'CONTRACT' | 'INTERN'
  quantity: number
  requirements: string
  requirementsEn?: string
  benefits: string
  benefitsEn?: string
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
