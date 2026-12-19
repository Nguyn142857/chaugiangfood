import { computed, nextTick, onMounted, onUnmounted, reactive, ref, useTemplateRef } from 'vue'
import { useRoute } from 'vue-router'
import { useI18n } from 'vue-i18n'
import { getOpenRecruitments, submitJobApplication } from '../../../services/recruitments'
import { isValidEmail } from '../../../utils/validation'
import { toJobItem, type JobItem, type RecruitmentResponse } from '../utils/jobFormat'

const MAX_CV_SIZE_BYTES = 50 * 1024 * 1024
const DEFAULT_EXPERIENCE = '1 - 3 năm'

export interface ApplicationForm {
  fullName: string
  email: string
  phone: string
  position: string
  experience: string
  portfolioOrLinkedIn: string
  coverNote: string
  cvFile: File | null
}

/** Ghép lời nhắn, kinh nghiệm và link portfolio thành thư giới thiệu gửi backend. */
function buildCoverLetter(form: ApplicationForm): string {
  const portfolio = form.portfolioOrLinkedIn.trim()
  return [
    form.coverNote.trim(),
    `Kinh nghiệm: ${form.experience}`,
    portfolio ? `Portfolio / LinkedIn: ${portfolio}` : ''
  ]
    .filter(Boolean)
    .join('\n\n')
}

/**
 * Toàn bộ xử lý của trang Tuyển dụng: tải danh sách vị trí, popup chi tiết
 * vị trí, chọn file CV và gửi hồ sơ ứng tuyển.
 *
 * Template của component phải có `ref="formSectionRef"` (khối form) và
 * `ref="fileInputRef"` (ô chọn file CV).
 */
export function useJobApplication() {
  const route = useRoute()
  const { locale } = useI18n()

  // --- Danh sách vị trí ---
  const recruitmentResponses = ref<RecruitmentResponse[]>([])
  const openJobs = computed(() =>
    recruitmentResponses.value.map((job) => toJobItem(job, locale.value))
  )
  const jobsLoading = ref(true)
  const jobsErrorMessage = ref('')

  // --- Popup chi tiết vị trí ---
  const jobDetailsOpen = ref(false)
  const selectedJobDetails = ref<JobItem | null>(null)

  // --- Form ứng tuyển ---
  const form = reactive<ApplicationForm>({
    fullName: '',
    email: '',
    phone: '',
    position: '',
    experience: DEFAULT_EXPERIENCE,
    portfolioOrLinkedIn: '',
    coverNote: '',
    cvFile: null
  })
  const fileInputRef = useTemplateRef<HTMLInputElement>('fileInputRef')
  const formSectionRef = useTemplateRef<HTMLElement>('formSectionRef')
  const submitting = ref(false)
  const submitted = ref(false)
  const errorMessage = ref('')
  const selectedJob = computed(() => openJobs.value.find((job) => job.id === form.position) || null)

  function scrollToForm() {
    formSectionRef.value?.scrollIntoView({ behavior: 'smooth', block: 'start' })
  }

  async function loadJobs() {
    jobsLoading.value = true
    jobsErrorMessage.value = ''
    try {
      const jobs = await getOpenRecruitments<RecruitmentResponse[]>()
      recruitmentResponses.value = jobs

      // Chọn sẵn vị trí theo ?position=<id> trên URL, nếu không có thì chọn vị trí đầu tiên
      const requestedPosition = typeof route.query.position === 'string' ? route.query.position : ''
      form.position = openJobs.value.some((job) => job.id === requestedPosition)
        ? requestedPosition
        : openJobs.value[0]?.id || ''

      if (route.hash === '#application') {
        await nextTick()
        scrollToForm()
      }
    } catch {
      jobsErrorMessage.value = 'Không thể tải danh sách vị trí tuyển dụng. Vui lòng thử lại sau.'
    } finally {
      jobsLoading.value = false
    }
  }

  function showJobDetails(job: JobItem) {
    selectedJobDetails.value = job
    jobDetailsOpen.value = true
  }

  function closeJobDetails() {
    jobDetailsOpen.value = false
    selectedJobDetails.value = null
  }

  function selectJobAndScroll(jobId: string) {
    if (!openJobs.value.some((job) => job.id === jobId)) return
    closeJobDetails()
    form.position = jobId
    errorMessage.value = ''
    submitted.value = false
    scrollToForm()
  }

  function handleKeydown(event: KeyboardEvent) {
    if (event.key === 'Escape' && jobDetailsOpen.value) {
      closeJobDetails()
    }
  }

  function handleFileChange(event: Event) {
    const target = event.target as HTMLInputElement
    const file = target.files?.[0] || null
    if (!file) {
      form.cvFile = null
      return
    }

    if (file.size > MAX_CV_SIZE_BYTES) {
      errorMessage.value = 'Dung lượng CV không được vượt quá 50MB.'
      target.value = ''
      form.cvFile = null
      return
    }

    errorMessage.value = ''
    submitted.value = false
    form.cvFile = file
  }

  /** Trả về thông báo lỗi kiểm tra dữ liệu, hoặc chuỗi rỗng nếu hợp lệ. */
  function validate(): string {
    if (!form.fullName.trim() || !form.email.trim() || !form.phone.trim()) {
      return 'Vui lòng nhập họ tên, email và số điện thoại.'
    }
    if (!isValidEmail(form.email.trim())) {
      return 'Vui lòng nhập địa chỉ email hợp lệ.'
    }
    if (!selectedJob.value) {
      return 'Vui lòng chọn một vị trí đang tuyển.'
    }
    if (!form.cvFile) {
      return 'Vui lòng đính kèm CV (PDF hoặc Word).'
    }
    return ''
  }

  function resetForm() {
    form.fullName = ''
    form.email = ''
    form.phone = ''
    form.experience = DEFAULT_EXPERIENCE
    form.portfolioOrLinkedIn = ''
    form.coverNote = ''
    form.cvFile = null
    if (fileInputRef.value) fileInputRef.value.value = ''
  }

  async function handleSubmit() {
    errorMessage.value = ''
    submitted.value = false

    const validationError = validate()
    const job = selectedJob.value
    if (validationError || !job || !form.cvFile) {
      errorMessage.value = validationError
      return
    }

    submitting.value = true
    try {
      const payload = new FormData()
      payload.append('fullName', form.fullName.trim())
      payload.append('email', form.email.trim())
      payload.append('phone', form.phone.trim())
      payload.append('coverLetter', buildCoverLetter(form))
      payload.append('cv', form.cvFile)

      await submitJobApplication(job.id, payload)

      submitted.value = true
      resetForm()
    } catch (error) {
      errorMessage.value = error instanceof Error
        ? error.message
        : 'Không thể gửi hồ sơ lúc này. Vui lòng thử lại sau.'
    } finally {
      submitting.value = false
    }
  }

  onMounted(() => {
    loadJobs()
    window.addEventListener('keydown', handleKeydown)
  })

  onUnmounted(() => {
    window.removeEventListener('keydown', handleKeydown)
  })

  return {
    openJobs,
    jobsLoading,
    jobsErrorMessage,
    loadJobs,
    jobDetailsOpen,
    selectedJobDetails,
    form,
    submitting,
    submitted,
    errorMessage,
    selectedJob,
    showJobDetails,
    closeJobDetails,
    selectJobAndScroll,
    handleFileChange,
    handleSubmit
  }
}
