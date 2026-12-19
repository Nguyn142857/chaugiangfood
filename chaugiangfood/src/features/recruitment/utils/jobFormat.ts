import { localizedText } from '../../../utils/localizedContent'

/** Vị trí tuyển dụng đã chuẩn hóa để hiển thị trên giao diện. */
export interface JobItem {
  id: string
  title: string
  department: string
  location: string
  type: string
  salary: string
  quantity: number
  deadline: string | null
  requirements: string
  benefits: string
}

/** Dữ liệu vị trí tuyển dụng do API `/api/recruitments` trả về. */
export interface RecruitmentResponse {
  id: number
  positionName: string
  positionNameEn?: string | null
  positionNameZh?: string | null
  department: string | null
  location: string | null
  employmentType: string
  quantity: number | null
  deadline: string | null
  requirements: string | null
  requirementsEn?: string | null
  requirementsZh?: string | null
  benefits: string | null
  benefitsEn?: string | null
  benefitsZh?: string | null
  salaryMin: number | string | null
  salaryMax: number | string | null
}

const employmentTypeLabels: Record<string, string> = {
  FULL_TIME: 'Toàn thời gian',
  PART_TIME: 'Bán thời gian',
  CONTRACT: 'Hợp đồng',
  INTERN: 'Thực tập'
}

export function formatSalary(min: number | string | null, max: number | string | null): string {
  if (min == null && max == null) return 'Thỏa thuận'
  const format = (value: number | string) => new Intl.NumberFormat('vi-VN').format(Number(value))
  if (min != null && max != null) return `${format(min)} - ${format(max)} VNĐ`
  return `${format(min ?? max ?? 0)} VNĐ`
}

/** Định dạng hạn nộp `yyyy-MM-dd` thành `dd/MM/yyyy`; trả về chuỗi rỗng nếu không hợp lệ. */
export function formatDeadline(value: string | null): string {
  if (!value) return ''
  const date = new Date(`${value}T00:00:00`)
  return Number.isNaN(date.getTime())
    ? ''
    : new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' }).format(date)
}

/** Tách nội dung nhiều dòng (yêu cầu, quyền lợi) thành danh sách, bỏ ký tự gạch đầu dòng. */
export function listDetails(value: string): string[] {
  return value
    .split(/\r?\n/)
    .map((item) => item.replace(/^[-•\s]+/, '').trim())
    .filter(Boolean)
}

/** Chuyển dữ liệu API thành nội dung theo ngôn ngữ hiện tại, có fallback khi chưa dịch. */
export function toJobItem(job: RecruitmentResponse, locale: string): JobItem {
  return {
    id: String(job.id),
    title: localizedText(locale, {
      vi: job.positionName, en: job.positionNameEn,
      zh: job.positionNameZh
    }),
    department: job.department || 'Châu Giang Food',
    location: job.location || 'TP. Hồ Chí Minh',
    type: employmentTypeLabels[job.employmentType] || job.employmentType.replaceAll('_', ' '),
    salary: formatSalary(job.salaryMin, job.salaryMax),
    quantity: job.quantity || 1,
    deadline: job.deadline,
    requirements: localizedText(locale, {
      vi: job.requirements, en: job.requirementsEn,
      zh: job.requirementsZh
    }),
    benefits: localizedText(locale, {
      vi: job.benefits, en: job.benefitsEn,
      zh: job.benefitsZh
    })
  }
}
