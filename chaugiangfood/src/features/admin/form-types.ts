import type {
  ApplicationStatus,
  ContactStatus,
  NewsStatus,
  ProductStatus,
  Recruitment,
  RecruitmentStatus
} from './types'

export interface ProductCategoryEditorForm {
  categoryId: number | null
  categoryName: string
  categoryNameEn: string
  isPrimary: boolean
}

export interface ProductEditorForm {
  id: number
  sku: string
  name: string
  nameEn: string
  slug: string
  shortDescription: string
  shortDescriptionEn: string
  description: string
  descriptionEn: string
  price: string
  stockQuantity: string
  manufacturer: string
  rawMaterials: string
  rawMaterialsEn: string
  volume: string
  packingSpecification: string
  safetyCertificate: string
  placeOfOrigin: string
  shelfLife: string
  salesLocations: string
  sellingPoints: string
  sellingPointsEn: string
  paymentTerms: string
  moq: string
  thumbnailUrl: string
  isFeatured: boolean
  status: ProductStatus
  categories: ProductCategoryEditorForm[]
}

export interface ArticleEditorForm {
  id: number
  title: string
  titleEn: string
  slug: string
  summary: string
  summaryEn: string
  content: string
  contentEn: string
  imageUrl: string
  videoUrl: string
  newsCategoryId: string
  eventType: 'NEWS' | 'EVENT'
  status: NewsStatus
  featured: boolean
}

export interface CategoryEditorForm {
  id: number
  name: string
  nameEn: string
  slug: string
  description: string
  descriptionEn: string
  imageUrl: string
  sortOrder: string
  active: boolean
}

export interface RecruitmentEditorForm {
  id: number
  positionCode: string
  positionName: string
  positionNameEn: string
  department: string
  location: string
  employmentType: Recruitment['employmentType']
  quantity: string
  requirements: string
  requirementsEn: string
  benefits: string
  benefitsEn: string
  salaryMin: string
  salaryMax: string
  deadline: string
  status: RecruitmentStatus
}

export interface ApplicationReviewForm {
  id: number
  status: ApplicationStatus
  internalNote: string
}

export interface ContactReviewForm {
  id: number
  status: ContactStatus
  responseNote: string
}
