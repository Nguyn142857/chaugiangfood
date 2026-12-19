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

export interface CertificationEditorForm {
  id: number
  certName: string
  certCode: string
  issuedBy: string
  certificateNumber: string
  issuedDate: string
  validUntil: string
  certificateUrl: string
  notes: string
}

/** Form loại bao bì; số để dạng chuỗi cho ô nhập, rỗng = chưa có số liệu. */
export interface PackagingTypeEditorForm {
  id: number
  code: string
  /** Loại vỏ: chỉ để lọc chất liệu trong form, backend suy ra từ chất liệu */
  kind: string
  material: string
  sizeMl: string
  /** Mã kiểu, rỗng = không có kiểu */
  style: string
  containerFeet: '' | '20' | '40'
  sortOrder: string
  options: { unitsPerCarton: string, cartonsPerContainer: string }[]
}

export interface ProductionModelEditorForm {
  id: number
  code: string
  name: string
  nameEn: string
  nameZh: string
  sortOrder: string
}

export interface ShelfLifeOptionEditorForm {
  id: number
  months: string
}

export interface NewsContentTypeEditorForm {
  id: number
  code: string
  urlSlug: string
  name: string
  nameEn: string
  nameZh: string
  sortOrder: string
}

export interface PackagingKindEditorForm {
  id: number
  code: string
  name: string
  nameEn: string
  nameZh: string
  unit: string
  unitEn: string
  unitZh: string
  sortOrder: string
}

export interface PackagingNodeEditorForm {
  id: number
  code: string
  parentCode: string
  name: string
  nameEn: string
  nameZh: string
  sortOrder: string
}

export interface ProductEditorForm {
  id: number
  sku: string
  name: string
  nameEn: string
  nameZh: string
  slug: string
  shortDescription: string
  shortDescriptionEn: string
  shortDescriptionZh: string
  description: string
  descriptionEn: string
  descriptionZh: string
  volume: string
  packingSpecification: string
  packingSpecificationEn: string
  packingSpecificationZh: string
  safetyCertificate: string
  safetyCertificateImageUrls: string[]
  /** Chứng nhận chọn từ thư viện (theo thứ tự chọn). */
  certificationIds: number[]
  sellingPoints: string
  sellingPointsEn: string
  sellingPointsZh: string
  /** Mã loại lon/chai (rỗng = chưa chọn, dùng chữ quy cách / MOQ tự nhập) */
  packagingType: string
  /** '' | 'OEM' | 'ODM' | 'OEM_ODM' */
  productionModel: string
  /** '' | '12' | '18' | '24' */
  shelfLifeMonths: string
  moq: string
  thumbnailUrl: string
  additionalImageUrls: string[]
  isFeatured: boolean
  status: ProductStatus
  categories: ProductCategoryEditorForm[]
}

export interface ArticleEditorForm {
  id: number
  title: string
  titleEn: string
  titleZh: string
  slug: string
  summary: string
  summaryEn: string
  summaryZh: string
  content: string
  contentEn: string
  contentZh: string
  imageUrl: string
  videoUrl: string
  seoTitle: string
  seoTitleEn: string
  seoTitleZh: string
  seoDescription: string
  seoDescriptionEn: string
  seoDescriptionZh: string
  newsCategoryId: string
  /** Mã loại nội dung (VD NEWS, EVENT) */
  eventType: string
  status: NewsStatus
  featured: boolean
}

export interface CategoryEditorForm {
  id: number
  name: string
  nameEn: string
  nameZh: string
  slug: string
  description: string
  descriptionEn: string
  descriptionZh: string
  imageUrl: string
  sortOrder: string
  active: boolean
}

export interface RecruitmentEditorForm {
  id: number
  positionCode: string
  positionName: string
  positionNameEn: string
  positionNameZh: string
  department: string
  location: string
  employmentType: Recruitment['employmentType']
  quantity: string
  requirements: string
  requirementsEn: string
  requirementsZh: string
  benefits: string
  benefitsEn: string
  benefitsZh: string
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
