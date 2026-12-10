<script setup lang="ts">
import { computed, nextTick, onMounted, reactive, ref } from 'vue'
import { useRoute } from 'vue-router'

interface JobItem {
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

interface RecruitmentResponse {
  id: number
  positionName: string
  department: string | null
  location: string | null
  employmentType: string
  quantity: number | null
  deadline: string | null
  requirements: string | null
  benefits: string | null
  salaryMin: number | string | null
  salaryMax: number | string | null
}

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const route = useRoute()
const openJobs = ref<JobItem[]>([])
const jobsLoading = ref(true)
const jobsErrorMessage = ref('')
const jobDetailsOpen = ref(false)
const selectedJobDetails = ref<JobItem | null>(null)
const employmentTypeLabels: Record<string, string> = {
  FULL_TIME: 'Toàn thời gian',
  PART_TIME: 'Bán thời gian',
  CONTRACT: 'Hợp đồng',
  INTERN: 'Thực tập'
}

function formatSalary(min: number | string | null, max: number | string | null) {
  if (min == null && max == null) return 'Negotiable'
  const format = (value: number | string) => new Intl.NumberFormat('vi-VN').format(Number(value))
  if (min != null && max != null) return `${format(min)} - ${format(max)} VND`
  return `${format(min ?? max ?? 0)} VND`
}

async function loadJobs() {
  jobsLoading.value = true
  jobsErrorMessage.value = ''
  try {
    const response = await fetch(`${apiBaseUrl}/api/recruitments`)
    if (!response.ok) throw new Error('Unable to load current openings.')
    const jobs = await response.json() as RecruitmentResponse[]
    openJobs.value = jobs.map((job) => ({
      id: String(job.id),
      title: job.positionName,
      department: job.department || 'Chau Giang Food',
      location: job.location || 'Vietnam',
      type: employmentTypeLabels[job.employmentType] || job.employmentType.replaceAll('_', ' '),
      salary: formatSalary(job.salaryMin, job.salaryMax),
      quantity: job.quantity || 1,
      deadline: job.deadline,
      requirements: job.requirements || '',
      benefits: job.benefits || ''
    }))
    const requestedPosition = typeof route.query.position === 'string' ? route.query.position : ''
    form.position = openJobs.value.some((job) => job.id === requestedPosition)
      ? requestedPosition
      : openJobs.value[0]?.id || ''
    if (route.hash === '#application') {
      await nextTick()
      formSectionRef.value?.scrollIntoView({ behavior: 'smooth', block: 'start' })
    }
  } catch {
    jobsErrorMessage.value = 'Không thể tải danh sách vị trí tuyển dụng. Vui lòng thử lại sau.'
  } finally {
    jobsLoading.value = false
  }
}

interface ApplicationForm {
  fullName: string
  email: string
  phone: string
  position: string
  experience: string
  portfolioOrLinkedIn: string
  coverNote: string
  cvFile: File | null
}

const form = reactive<ApplicationForm>({
  fullName: '',
  email: '',
  phone: '',
  position: '',
  experience: '1 - 3 năm',
  portfolioOrLinkedIn: '',
  coverNote: '',
  cvFile: null
})

const fileInputRef = ref<HTMLInputElement | null>(null)
const formSectionRef = ref<HTMLElement | null>(null)
const submitting = ref(false)
const submitted = ref(false)
const errorMessage = ref('')
const selectedJob = computed(() => openJobs.value.find((job) => job.id === form.position) || null)

const isValidEmail = (email: string) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)

function selectJobAndScroll(jobId: string) {
  if (!openJobs.value.some((job) => job.id === jobId)) return
  jobDetailsOpen.value = false
  selectedJobDetails.value = null
  form.position = jobId
  errorMessage.value = ''
  submitted.value = false
  formSectionRef.value?.scrollIntoView({ behavior: 'smooth', block: 'start' })
}

function showJobDetails(job: JobItem) {
  selectedJobDetails.value = job
  jobDetailsOpen.value = true
}

function closeJobDetails() {
  jobDetailsOpen.value = false
  selectedJobDetails.value = null
}

function formatDeadline(value: string | null) {
  if (!value) return ''
  const date = new Date(`${value}T00:00:00`)
  return Number.isNaN(date.getTime())
    ? ''
    : new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' }).format(date)
}

function listDetails(value: string) {
  return value.split(/\r?\n/).map((item) => item.replace(/^[-•\s]+/, '').trim()).filter(Boolean)
}

function handleFileChange(event: Event) {
  const target = event.target as HTMLInputElement
  const file = target.files?.[0] || null
  if (file) {
    const maxSize = 50 * 1024 * 1024 // 50MB
    if (file.size > maxSize) {
      errorMessage.value = 'Dung lượng CV không được vượt quá 50M B.'
      target.value = ''
      form.cvFile = null
      return
    }
    errorMessage.value = ''
    form.cvFile = file
  }
}

async function handleSubmit() {
  errorMessage.value = ''
  submitted.value = false

  if (!form.fullName.trim() || !form.email.trim() || !form.phone.trim()) {
    errorMessage.value = 'Vui lòng nhập họ tên, email và số điện thoại.'
    return
  }

  if (!isValidEmail(form.email.trim())) {
    errorMessage.value = 'Vui lòng nhập địa chỉ email hợp lệ.'
    return
  }

  if (!form.cvFile) {
    errorMessage.value = 'Vui lòng đính kèm CV (PDF hoặc Word).'
    return
  }

  submitting.value = true
  try {
    const job = openJobs.value.find((item) => item.id === form.position)
    if (!job) {
      errorMessage.value = 'Vui lòng chọn một vị trí đang tuyển.'
      return
    }

    const payload = new FormData()
    payload.append('fullName', form.fullName.trim())
    payload.append('email', form.email.trim())
    payload.append('phone', form.phone.trim())
    payload.append(
      'coverLetter',
      [
        form.coverNote.trim(),
        `Kinh nghiệm: ${form.experience}`,
        form.portfolioOrLinkedIn.trim() ? `Portfolio / LinkedIn: ${form.portfolioOrLinkedIn.trim()}` : ''
      ].filter(Boolean).join('\n\n')
    )
    payload.append('cv', form.cvFile)

    const response = await fetch(`${apiBaseUrl}/api/recruitments/${job.id}/applications`, {
      method: 'POST',
      body: payload
    })
    if (!response.ok) {
      const message = await response.text()
      throw new Error(message || 'Không thể gửi hồ sơ lúc này.')
    }

    submitted.value = true
    form.fullName = ''
    form.email = ''
    form.phone = ''
    form.experience = '1 - 3 năm'
    form.portfolioOrLinkedIn = ''
    form.coverNote = ''
    form.cvFile = null
    if (fileInputRef.value) fileInputRef.value.value = ''
  } catch (error) {
    errorMessage.value = error instanceof Error
      ? error.message
      : 'Không thể gửi hồ sơ lúc này. Vui lòng thử lại sau.'
  } finally {
    submitting.value = false
  }
}

onMounted(loadJobs)
</script>

<template>
  <section class="recruitment-page" aria-labelledby="recruitment-heading">
    <header class="recruitment-hero">
      <div class="recruitment-hero-inner">
        <p class="recruitment-eyebrow"><span></span> SỰ NGHIỆP TẠI CHÂU GIANG FOOD</p>
        <h1 id="recruitment-heading">Cùng chúng tôi<br /><em>tạo nên giá trị.</em></h1>
        <p class="recruitment-lead">
          Mỗi hành trình phát triển đều bắt đầu từ những con người tận tâm. Hãy cùng xây dựng tương lai ngành thực phẩm Việt Nam.
        </p>
        <div class="recruitment-hero-actions">
          <a href="#open-positions" class="recruitment-primary-link">Khám phá vị trí <span aria-hidden="true">↓</span></a>
          <span class="recruitment-open-count"><strong>{{ openJobs.length }}</strong> vị trí đang tuyển</span>
        </div>
      </div>
      <div class="recruitment-hero-art" aria-hidden="true">
        <div class="hero-art-ring hero-art-ring-one"></div>
        <div class="hero-art-ring hero-art-ring-two"></div>
        <span class="hero-art-label">GROW<br />TOGETHER</span>
      </div>
    </header>

    <div class="recruitment-container">
      <section id="open-positions" class="jobs-section" aria-labelledby="jobs-heading">
        <div class="section-heading">
          <div>
            <p class="section-kicker">CƠ HỘI NGHỀ NGHIỆP</p>
            <h2 id="jobs-heading" class="section-title">Vị trí đang tuyển</h2>
          </div>
          <span v-if="!jobsLoading && openJobs.length" class="positions-count">{{ openJobs.length }} cơ hội</span>
        </div>
        <p v-if="jobsLoading" class="jobs-state" role="status">Đang tải vị trí tuyển dụng...</p>
        <div v-else-if="jobsErrorMessage" class="jobs-state jobs-state-error" role="alert">
          {{ jobsErrorMessage }}
          <button type="button" @click="loadJobs">Thử lại</button>
        </div>
        <p v-else-if="!openJobs.length" class="jobs-state">Hiện chưa có vị trí tuyển dụng. Vui lòng quay lại trong thời gian tới.</p>
        <div class="jobs-grid">
          <article
            v-for="job in openJobs"
            :key="job.id"
            class="job-card"
            :class="{ 'is-selected': form.position === job.id }"
          >
            <div class="job-card-top">
              <span class="job-badge">{{ job.department }}</span>
              <span class="job-type">{{ job.type }}</span>
            </div>
            <h3 class="job-title">{{ job.title }}</h3>
            <ul class="job-meta">
              <li><i class="bi bi-geo-alt"></i><span>{{ job.location }}</span></li>
              <li><i class="bi bi-cash-stack"></i><span>{{ job.salary }}</span></li>
              <li><i class="bi bi-people"></i><span>{{ job.quantity }} vị trí</span></li>
              <li v-if="formatDeadline(job.deadline)"><i class="bi bi-calendar3"></i><span>Hạn nộp {{ formatDeadline(job.deadline) }}</span></li>
            </ul>
            <div v-if="listDetails(job.requirements).length" class="job-highlights">
              <p>Yêu cầu chính</p>
              <ul>
                <li v-for="item in listDetails(job.requirements).slice(0, 2)" :key="item">{{ item }}</li>
              </ul>
            </div>
            <button type="button" class="job-details-btn" @click="showJobDetails(job)">
              Xem chi tiết vị trí
              <span aria-hidden="true">⌄</span>
            </button>
            <button type="button" class="apply-quick-btn" @click="selectJobAndScroll(job.id)">
              {{ form.position === job.id ? 'Đang chọn vị trí này' : 'Ứng tuyển vị trí này' }}
              <span aria-hidden="true">↗</span>
            </button>
          </article>
        </div>
      </section>

      <div v-if="jobDetailsOpen && selectedJobDetails" class="job-detail-backdrop" @click.self="closeJobDetails">
        <section class="job-detail-modal" role="dialog" aria-modal="true" aria-labelledby="job-detail-title">
          <header class="job-detail-heading">
            <div>
              <p class="section-kicker">CƠ HỘI NGHỀ NGHIỆP</p>
              <h2 id="job-detail-title">{{ selectedJobDetails.title }}</h2>
            </div>
            <button type="button" class="job-detail-close" aria-label="Đóng chi tiết vị trí" @click="closeJobDetails">×</button>
          </header>
          <div class="job-detail-meta">
            <div><small>Phòng ban</small><strong>{{ selectedJobDetails.department }}</strong></div>
            <div><small>Địa điểm</small><strong>{{ selectedJobDetails.location }}</strong></div>
            <div><small>Hình thức</small><strong>{{ selectedJobDetails.type }}</strong></div>
            <div><small>Mức lương</small><strong>{{ selectedJobDetails.salary }}</strong></div>
            <div><small>Số lượng</small><strong>{{ selectedJobDetails.quantity }} vị trí</strong></div>
            <div><small>Hạn nộp hồ sơ</small><strong>{{ formatDeadline(selectedJobDetails.deadline) || 'Chưa cập nhật' }}</strong></div>
          </div>
          <div class="job-detail-section">
            <h3>Yêu cầu công việc</h3>
            <ul v-if="listDetails(selectedJobDetails.requirements).length">
              <li v-for="(item, index) in listDetails(selectedJobDetails.requirements)" :key="`requirement-${index}`">{{ item }}</li>
            </ul>
            <p v-else>Thông tin đang được cập nhật.</p>
          </div>
          <div class="job-detail-section">
            <h3>Quyền lợi</h3>
            <ul v-if="listDetails(selectedJobDetails.benefits).length">
              <li v-for="(item, index) in listDetails(selectedJobDetails.benefits)" :key="`benefit-${index}`">{{ item }}</li>
            </ul>
            <p v-else>Thông tin đang được cập nhật.</p>
          </div>
          <footer class="job-detail-actions">
            <button type="button" class="job-detail-cancel" @click="closeJobDetails">Đóng</button>
            <button type="button" class="job-detail-apply" @click="selectJobAndScroll(selectedJobDetails.id)">Ứng tuyển vị trí này <span aria-hidden="true">→</span></button>
          </footer>
        </section>
      </div>

      <div id="application" ref="formSectionRef" class="apply-grid">
        <section class="apply-form-card" aria-labelledby="application-heading">
          <div class="form-heading">
            <p class="section-kicker">BƯỚC TIẾP THEO</p>
            <h2 id="application-heading">Gửi hồ sơ ứng tuyển</h2>
            <p class="form-subtitle">Điền thông tin và đính kèm CV. Bộ phận nhân sự sẽ liên hệ với bạn trong thời gian sớm nhất.</p>
          </div>

          <div v-if="selectedJob" class="selected-position">
            <span class="selected-position-icon"><i class="bi bi-briefcase"></i></span>
            <span><small>BẠN ĐANG ỨNG TUYỂN</small><strong>{{ selectedJob.title }}</strong></span>
            <a href="#open-positions">Đổi vị trí</a>
          </div>

          <form class="apply-form" @submit.prevent="handleSubmit" novalidate>
            <div class="form-row">
              <div class="form-group">
                <label for="app-fullname">Họ và tên <span class="required">*</span></label>
                <input
                  id="app-fullname"
                  v-model="form.fullName"
                  type="text"
                  placeholder="Nguyen Van A"
                  autocomplete="name"
                  required
                />
              </div>

              <div class="form-group">
                <label for="app-phone">Số điện thoại <span class="required">*</span></label>
                <input
                  id="app-phone"
                  v-model="form.phone"
                  type="tel"
                  placeholder="+84 901 234 567"
                  autocomplete="tel"
                  required
                />
              </div>
            </div>

            <div class="form-row">
              <div class="form-group">
                <label for="app-email">Địa chỉ email <span class="required">*</span></label>
                <input
                  id="app-email"
                  v-model="form.email"
                  type="email"
                  placeholder="candidate@email.com"
                  autocomplete="email"
                  required
                />
              </div>

              <div class="form-group">
                <label for="app-exp">Kinh nghiệm làm việc</label>
                <select id="app-exp" v-model="form.experience">
                  <option value="Mới tốt nghiệp / Dưới 1 năm">Mới tốt nghiệp / Dưới 1 năm</option>
                  <option value="1 - 3 năm">1 - 3 năm</option>
                  <option value="3 - 5 năm">3 - 5 năm</option>
                  <option value="Trên 5 năm">Trên 5 năm</option>
                </select>
              </div>
            </div>

            <div class="form-group">
              <label for="app-position">Vị trí ứng tuyển <span class="required">*</span></label>
              <select id="app-position" v-model="form.position" required>
                <option value="" disabled>Chọn vị trí bạn quan tâm</option>
                <option v-for="job in openJobs" :key="job.id" :value="job.id">
                  {{ job.title }}
                </option>
              </select>
            </div>

            <div class="form-group">
              <label for="app-cv">CV / Hồ sơ năng lực <span class="required">*</span></label>
              <label for="app-cv" class="file-upload-box" :class="{ 'has-file': form.cvFile }">
                <i class="bi bi-cloud-arrow-up-fill upload-icon"></i>
                <span v-if="!form.cvFile" class="upload-text">
                  <strong>Nhấn để tải CV lên</strong><br />
                  <small>Định dạng PDF, DOC, DOCX · Tối đa 50MB</small>
                </span>
                <span v-else class="upload-text text-success fw-semibold">
                  <i class="bi bi-file-earmark-check-fill me-1"></i>
                  {{ form.cvFile.name }}
                </span>
                <input
                  id="app-cv"
                  ref="fileInputRef"
                  type="file"
                  accept=".pdf,.doc,.docx"
                  class="visually-hidden"
                  @change="handleFileChange"
                />
              </label>
            </div>

            <div class="form-group">
              <label for="app-portfolio">Portfolio / LinkedIn</label>
              <input
                id="app-portfolio"
                v-model="form.portfolioOrLinkedIn"
                type="url"
                placeholder="https://..."
                autocomplete="url"
              />
            </div>

            <div class="form-group">
              <label for="app-note">Lời giới thiệu</label>
              <textarea
                id="app-note"
                v-model="form.coverNote"
                rows="4"
                placeholder="Chia sẻ ngắn gọn về thế mạnh, mức lương mong muốn hoặc thời gian có thể bắt đầu..."
              />
            </div>

            <p v-if="errorMessage" class="form-feedback error-feedback" role="alert">
              {{ errorMessage }}
            </p>
            <p v-if="submitted" class="form-feedback success-feedback" role="status">
              Hồ sơ đã được gửi thành công. Cảm ơn bạn đã quan tâm đến Châu Giang Food!
            </p>

            <div class="form-actions">
              <button type="submit" class="submit-button" :disabled="submitting || jobsLoading || !openJobs.length">
                {{ submitting ? 'Đang gửi hồ sơ...' : 'Gửi hồ sơ ứng tuyển' }}
                <span v-if="!submitting" aria-hidden="true">→</span>
              </button>
              <small>Thông tin của bạn được sử dụng cho mục đích tuyển dụng.</small>
            </div>
          </form>
        </section>

        <aside class="hr-info-card" aria-label="Thông tin nhân sự và quyền lợi">
          <p class="section-kicker">LÀM VIỆC CÙNG CHÚNG TÔI</p>
          <h2>Một môi trường để bạn phát triển</h2>
          <p class="info-subtitle">Cùng tạo ra sản phẩm chất lượng và lan tỏa giá trị Việt.</p>

          <ul class="benefit-list">
            <li>
              <span class="benefit-icon"><i class="bi bi-globe-asia-australia"></i></span>
              <div>
                <strong>Cơ hội vươn ra thị trường quốc tế</strong>
                <p>Đồng hành cùng đối tác và khách hàng tại nhiều thị trường trên thế giới.</p>
              </div>
            </li>
            <li>
              <span class="benefit-icon"><i class="bi bi-shield-check"></i></span>
              <div>
                <strong>Môi trường làm việc chuyên nghiệp</strong>
                <p>Đề cao sự an toàn, hợp tác và tinh thần cải tiến trong công việc.</p>
              </div>
            </li>
            <li>
              <span class="benefit-icon"><i class="bi bi-award"></i></span>
              <div>
                <strong>Chính sách đãi ngộ phù hợp</strong>
                <p>Chế độ được trao đổi cụ thể theo từng vị trí và năng lực ứng viên.</p>
              </div>
            </li>
          </ul>

          <div class="hr-direct-box">
            <strong>Cần hỗ trợ thêm?</strong>
            <p class="mb-1">Liên hệ bộ phận nhân sự</p>
            <p class="mb-1">
              <a href="mailto:chaugiangfood@gmail.com">chaugiangfood@gmail.com</a>
            </p>
            <p class="mb-0">
              <a href="tel:+84903722771">+(84) 903 722 771</a>
            </p>
          </div>
        </aside>
      </div>
    </div>
  </section>
</template>

<style scoped>
.recruitment-page {
  padding: 3rem 0 4.5rem;
  color: #23332a;
}

.recruitment-container {
  width: min(1240px, calc(100% - 40px));
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  gap: 2.75rem;
}

.recruitment-header {
  max-width: 760px;
  margin: 0 auto;
  text-align: center;
}

.recruitment-eyebrow {
  margin: 0 0 0.35rem;
  color: #08733c;
  font-size: 0.85rem;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
}

.recruitment-header h1 {
  margin: 0 0 0.65rem;
  color: #1e3928;
  font-size: clamp(1.85rem, 3.5vw, 2.5rem);
  font-weight: 700;
}

.recruitment-lead {
  margin: 0;
  color: #53645a;
  font-size: 1.02rem;
  line-height: 1.7;
}

.section-title {
  color: #1e3928;
  font-size: 1.4rem;
  font-weight: 700;
  margin-bottom: 1.25rem;
}

/* Jobs Grid */
.jobs-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 1.25rem;
}

.job-card {
  display: flex;
  flex-direction: column;
  padding: 1.5rem;
  border: 1px solid #d8e7d3;
  border-radius: 16px;
  background: #ffffff;
  box-shadow: 0 6px 20px rgba(8, 115, 60, 0.05);
  transition: transform 0.2s ease, border-color 0.2s ease;
}

.job-card:hover {
  transform: translateY(-3px);
  border-color: #8cc540;
}

.job-card-top {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 0.5rem;
  margin-bottom: 0.85rem;
}

.job-badge {
  padding: 0.25rem 0.65rem;
  border-radius: 999px;
  background: #eef7ea;
  color: #08733c;
  font-size: 0.78rem;
  font-weight: 700;
}

.job-type {
  color: #627268;
  font-size: 0.82rem;
  font-weight: 600;
}

.job-title {
  margin: 0 0 0.85rem;
  color: #1e3928;
  font-size: 1.12rem;
  font-weight: 700;
  line-height: 1.35;
}

.job-meta {
  list-style: none;
  padding: 0;
  margin: 0 0 1.25rem;
  display: flex;
  flex-direction: column;
  gap: 0.45rem;
  color: #53645a;
  font-size: 0.88rem;
}

.job-meta i {
  color: #08733c;
  margin-right: 0.35rem;
}

.apply-quick-btn {
  margin-top: auto;
  align-self: flex-start;
  background: none;
  border: none;
  padding: 0;
  color: #08733c;
  font-weight: 700;
  font-size: 0.92rem;
  cursor: pointer;
}

.apply-quick-btn:hover {
  text-decoration: underline;
}

/* Form & Sidebar Grid */
.apply-grid {
  display: grid;
  grid-template-columns: minmax(0, 1.2fr) minmax(0, 0.8fr);
  gap: clamp(1.25rem, 3vw, 2rem);
  align-items: start;
}

.apply-form-card {
  padding: clamp(1.5rem, 3vw, 2.25rem);
  border: 1px solid #e4eae3;
  border-radius: 16px;
  background: #ffffff;
  box-shadow: 0 8px 24px rgba(27, 66, 39, 0.06);
}

.apply-form-card h2 {
  margin: 0 0 0.35rem;
  color: #1e3928;
  font-size: 1.35rem;
  font-weight: 700;
}

.form-subtitle {
  margin: 0 0 1.4rem;
  color: #627268;
  font-size: 0.94rem;
}

.apply-form {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.form-row {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 1rem;
}

.form-group {
  display: flex;
  flex-direction: column;
  gap: 0.4rem;
  text-align: left;
}

.form-group label {
  color: #1e3928;
  font-size: 0.9rem;
  font-weight: 600;
}

.required {
  color: #c93b2b;
}

.form-group input,
.form-group select,
.form-group textarea {
  width: 100%;
  padding: 0.72rem 0.9rem;
  border: 1px solid #cfd9ce;
  border-radius: 10px;
  background: #ffffff;
  color: #1e3928;
  font: inherit;
  font-size: 0.95rem;
  transition: border-color 0.2s ease, box-shadow 0.2s ease;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #8cc540;
  box-shadow: 0 0 0 3px rgba(140, 197, 64, 0.22);
}

/* Upload CV Box */
.file-upload-box {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
  padding: 1.25rem;
  border: 1.5px dashed #9fc596;
  border-radius: 12px;
  background: #f8fbf6;
  cursor: pointer;
  transition: border-color 0.2s ease, background-color 0.2s ease;
}

.file-upload-box:hover {
  border-color: #08733c;
  background: #f0f7ec;
}

.file-upload-box.has-file {
  border-style: solid;
  border-color: #08733c;
  background: #eef7ea;
}

.upload-icon {
  font-size: 1.75rem;
  color: #08733c;
  margin-bottom: 0.35rem;
}

.upload-text {
  font-size: 0.9rem;
  color: #46594e;
  line-height: 1.4;
}

.form-feedback {
  margin: 0;
  padding: 0.75rem 1rem;
  border-radius: 10px;
  font-size: 0.92rem;
  font-weight: 500;
}

.error-feedback {
  background: #fdf2f1;
  border: 1px solid #f2c7c2;
  color: #a5342b;
}

.success-feedback {
  background: #f1f8ee;
  border: 1px solid #c7e2be;
  color: #08733c;
}

.submit-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 190px;
  min-height: 46px;
  padding: 0.7rem 1.5rem;
  border: 0;
  border-radius: 9999px;
  background: linear-gradient(135deg, #8cc540 0%, #08733c 100%);
  color: #ffffff;
  font: inherit;
  font-size: 0.98rem;
  font-weight: 600;
  cursor: pointer;
  transition: transform 0.18s ease, filter 0.18s ease;
}

.submit-button:hover:not(:disabled) {
  filter: brightness(1.05);
  transform: translateY(-1px);
}

.submit-button:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

/* HR Sidebar */
.hr-info-card {
  padding: clamp(1.5rem, 3vw, 2.25rem);
  border: 1px solid #d8e7d3;
  border-radius: 16px;
  background: linear-gradient(180deg, #f8fbf6 0%, #f0f7ec 100%);
  box-shadow: 0 8px 24px rgba(5, 115, 59, 0.06);
}

.hr-info-card h2 {
  margin: 0 0 0.35rem;
  color: #1e3928;
  font-size: 1.35rem;
  font-weight: 700;
}

.info-subtitle {
  margin: 0 0 1.35rem;
  color: #08733c;
  font-size: 0.92rem;
  font-weight: 600;
}

.benefit-list {
  list-style: none;
  padding: 0;
  margin: 0 0 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 1.15rem;
}

.benefit-list li {
  display: flex;
  align-items: flex-start;
  gap: 0.85rem;
}

.benefit-icon {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  background: #ffffff;
  border: 1px solid #d8e7d3;
  color: #08733c;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  font-size: 1.05rem;
}

.benefit-list strong {
  display: block;
  margin-bottom: 0.2rem;
  color: #1e3928;
  font-size: 0.94rem;
}

.benefit-list p {
  margin: 0;
  color: #53645a;
  font-size: 0.9rem;
  line-height: 1.55;
}

.hr-direct-box {
  padding: 1rem 1.15rem;
  border-radius: 12px;
  background: #ffffff;
  border: 1px solid #d8e7d3;
  font-size: 0.9rem;
  color: #23332a;
}

.hr-direct-box strong {
  display: block;
  color: #1e3928;
  margin-bottom: 0.35rem;
}

.hr-direct-box a {
  color: #08733c;
  font-weight: 600;
  text-decoration: none;
}

.hr-direct-box a:hover {
  text-decoration: underline;
}

@media (max-width: 960px) {
  .jobs-grid {
    grid-template-columns: 1fr;
  }

  .apply-grid {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 600px) {
  .recruitment-container {
    width: calc(100% - 28px);
  }

  .form-row {
    grid-template-columns: 1fr;
  }

  .submit-button {
    width: 100%;
  }
}

.recruitment-page {
  padding: 0 0 6rem;
  background: #fbfcf8;
  color: #19332a;
}

.recruitment-hero {
  position: relative;
  min-height: 460px;
  display: flex;
  align-items: center;
  overflow: hidden;
  background:
    radial-gradient(ellipse at 82% 25%, rgba(166, 207, 82, .2), transparent 28%),
    linear-gradient(115deg, #073d2c 0%, #075b36 60%, #0c7143 100%);
  color: #fff;
}

.recruitment-hero-inner {
  position: relative;
  z-index: 1;
  width: min(1180px, calc(100% - 48px));
  margin: 0 auto;
  padding: 64px 0;
}

.recruitment-eyebrow {
  margin: 0 0 18px;
  color: #b7d978;
  font-size: .73rem;
  font-weight: 800;
  letter-spacing: .16em;
}

.recruitment-eyebrow span {
  display: inline-block;
  width: 25px;
  height: 2px;
  margin: 0 8px 3px 0;
  background: #b7d978;
}

.recruitment-hero h1 {
  margin: 0;
  color: #fff;
  font-size: clamp(2.8rem, 6.5vw, 5.3rem);
  font-weight: 700;
  letter-spacing: -.055em;
  line-height: .98;
}

.recruitment-hero h1 em {
  color: #b7d978;
  font-family: Georgia, serif;
  font-weight: 400;
}

.recruitment-lead {
  max-width: 590px;
  margin: 22px 0 24px;
  color: rgba(255, 255, 255, .78);
  font-size: 1rem;
  line-height: 1.8;
}

.recruitment-hero-actions {
  display: flex;
  align-items: center;
  gap: 24px;
}

.recruitment-primary-link {
  display: inline-flex;
  align-items: center;
  gap: 18px;
  padding: 12px 17px;
  border-radius: 999px;
  background: #b7d978;
  color: #173c2b;
  font-size: .86rem;
  font-weight: 800;
  text-decoration: none;
  transition: background .2s ease, transform .2s ease;
}

.recruitment-primary-link:hover {
  transform: translateY(-2px);
  background: #c9e694;
  color: #173c2b;
}

.recruitment-open-count {
  color: rgba(255, 255, 255, .75);
  font-size: .85rem;
}

.recruitment-open-count strong {
  margin-right: 4px;
  color: #fff;
  font-size: 1.2rem;
}

.recruitment-hero-art {
  position: absolute;
  top: 50%;
  right: max(8vw, calc((100vw - 1180px) / 2));
  width: min(340px, 30vw);
  aspect-ratio: 1;
  border: 1px solid rgba(255, 255, 255, .22);
  border-radius: 50%;
  transform: translateY(-50%) rotate(-12deg);
}

.hero-art-ring {
  position: absolute;
  inset: 12%;
  border: 1px solid rgba(183, 217, 120, .5);
  border-radius: 50%;
}

.hero-art-ring-two {
  inset: 25%;
  border-color: rgba(255, 255, 255, .3);
}

.hero-art-label {
  position: absolute;
  top: 50%;
  left: 50%;
  color: #b7d978;
  font-size: clamp(1.05rem, 2vw, 1.5rem);
  font-weight: 800;
  letter-spacing: .16em;
  line-height: 1.15;
  text-align: center;
  transform: translate(-50%, -50%) rotate(12deg);
}

.recruitment-container {
  width: min(1180px, calc(100% - 48px));
  gap: 4rem;
  padding-top: 68px;
}

.section-heading {
  display: flex;
  align-items: end;
  justify-content: space-between;
  gap: 20px;
  margin-bottom: 25px;
}

.section-kicker {
  margin: 0 0 8px;
  color: #719a3d;
  font-size: .7rem;
  font-weight: 800;
  letter-spacing: .15em;
}

.section-title {
  margin: 0;
  color: #19332a;
  font-size: clamp(1.8rem, 3.5vw, 2.6rem);
  font-weight: 700;
  letter-spacing: -.04em;
}

.positions-count {
  padding: 8px 13px;
  border: 1px solid #dfe8d8;
  border-radius: 999px;
  background: #fff;
  color: #496149;
  font-size: .78rem;
  font-weight: 700;
}

.jobs-grid {
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 18px;
}

.job-card {
  min-height: 100%;
  padding: 23px;
  border-color: #e5ebe1;
  border-radius: 13px;
  box-shadow: 0 6px 24px rgba(27, 66, 39, .045);
}

.job-card:hover,
.job-card.is-selected {
  border-color: #8dbd4a;
  box-shadow: 0 14px 34px rgba(27, 66, 39, .1);
}

.job-card.is-selected {
  background: linear-gradient(180deg, #fbfef8 0%, #fff 60%);
}

.job-card-top {
  align-items: flex-start;
  margin-bottom: 18px;
}

.job-badge {
  max-width: 65%;
  padding: 6px 10px;
  background: #eff6e8;
  color: #557a30;
  font-size: .69rem;
  letter-spacing: .02em;
}

.job-type {
  padding-top: 4px;
  color: #839087;
  font-size: .72rem;
  text-align: right;
  text-transform: capitalize;
}

.job-title {
  min-height: 3rem;
  margin-bottom: 16px;
  color: #19332a;
  font-size: 1.25rem;
  letter-spacing: -.02em;
}

.job-meta {
  gap: 10px;
  margin-bottom: 18px;
  color: #65756c;
  font-size: .81rem;
}

.job-meta li {
  display: flex;
  align-items: flex-start;
  gap: 9px;
}

.job-meta i {
  width: 16px;
  margin: 1px 0 0;
  color: #759c40;
}

.job-highlights {
  margin: auto 0 18px;
  padding: 13px 14px;
  border-radius: 9px;
  background: #f7f9f4;
}

.job-highlights p {
  margin: 0 0 7px;
  color: #506849;
  font-size: .72rem;
  font-weight: 800;
}

.job-highlights ul {
  display: grid;
  gap: 5px;
  margin: 0;
  padding: 0;
  color: #748078;
  font-size: .76rem;
  line-height: 1.45;
  list-style: none;
}

.job-highlights li {
  display: -webkit-box;
  overflow: hidden;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 1;
}

.apply-quick-btn {
  display: flex;
  width: 100%;
  align-items: center;
  justify-content: space-between;
  margin-top: 0;
  padding: 12px 0 0;
  border-top: 1px solid #edf0ea;
  color: #075b36;
  font-size: .82rem;
}

.apply-quick-btn span {
  color: #87ae46;
  font-size: 1rem;
}

.job-details-btn {
  display: flex;
  width: 100%;
  align-items: center;
  justify-content: space-between;
  margin-top: auto;
  padding: 8px 0;
  border: 0;
  background: transparent;
  color: #65756c;
  font: inherit;
  font-size: .78rem;
  font-weight: 700;
  text-align: left;
  cursor: pointer;
}

.job-details-btn:hover {
  color: #075b36;
}

.job-detail-backdrop {
  position: fixed;
  z-index: 1200;
  inset: 0;
  display: grid;
  place-items: center;
  overflow-y: auto;
  padding: 20px;
  background: rgba(9, 29, 19, .72);
}

.job-detail-modal {
  width: min(100%, 700px);
  max-height: calc(100vh - 40px);
  overflow-y: auto;
  padding: clamp(20px, 4vw, 32px);
  border: 1px solid #e5ebe1;
  border-radius: 18px;
  background: #fff;
  box-shadow: 0 24px 80px rgba(0, 0, 0, .24);
}

.job-detail-heading {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 18px;
  margin-bottom: 22px;
}

.job-detail-heading .section-kicker {
  margin-bottom: 7px;
}

.job-detail-heading h2 {
  margin: 0;
  color: #19332a;
  font-size: clamp(1.35rem, 3vw, 1.8rem);
  line-height: 1.25;
}

.job-detail-close {
  flex: 0 0 auto;
  width: 36px;
  height: 36px;
  border: 0;
  border-radius: 10px;
  background: #f1f5f2;
  color: #53645a;
  font-size: 25px;
  line-height: 1;
  cursor: pointer;
}

.job-detail-meta {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px;
  padding: 16px;
  border-radius: 12px;
  background: #f7f9f4;
}

.job-detail-meta div {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.job-detail-meta small {
  color: #839087;
  font-size: .68rem;
  font-weight: 800;
  letter-spacing: .04em;
  text-transform: uppercase;
}

.job-detail-meta strong {
  color: #31483b;
  font-size: .84rem;
}

.job-detail-section {
  margin-top: 21px;
}

.job-detail-section h3 {
  margin: 0 0 9px;
  color: #19332a;
  font-size: 1rem;
}

.job-detail-section ul {
  display: grid;
  gap: 8px;
  margin: 0;
  padding-left: 20px;
  color: #5d6d63;
  font-size: .88rem;
  line-height: 1.65;
}

.job-detail-section p {
  margin: 0;
  color: #839087;
  font-size: .85rem;
}

.job-detail-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 26px;
  padding-top: 17px;
  border-top: 1px solid #edf0ea;
}

.job-detail-cancel,
.job-detail-apply {
  min-height: 42px;
  padding: 0 17px;
  border-radius: 999px;
  font: inherit;
  font-size: .82rem;
  font-weight: 700;
  cursor: pointer;
}

.job-detail-cancel {
  border: 1px solid #dfe8d8;
  background: #fff;
  color: #53645a;
}

.job-detail-apply {
  border: 0;
  background: #08733c;
  color: #fff;
}

.job-detail-apply:hover {
  background: #075b36;
}

.jobs-state {
  margin: 0;
  padding: 25px;
  border: 1px dashed #d7e2d4;
  border-radius: 12px;
  color: #65756c;
  text-align: center;
}

.jobs-state-error button {
  margin-left: 10px;
  padding: 7px 12px;
  border: 0;
  border-radius: 999px;
  background: #075b36;
  color: #fff;
  font: inherit;
  font-size: .8rem;
  font-weight: 700;
  cursor: pointer;
}

.apply-grid {
  grid-template-columns: minmax(0, 1.25fr) minmax(300px, .75fr);
  gap: 22px;
}

.apply-form-card,
.hr-info-card {
  border: 1px solid #e5ebe1;
  border-radius: 14px;
  box-shadow: 0 10px 34px rgba(27, 66, 39, .055);
}

.apply-form-card {
  padding: clamp(22px, 3.5vw, 38px);
}

.form-heading h2,
.hr-info-card h2 {
  margin: 0;
  color: #19332a;
  font-size: clamp(1.45rem, 2.4vw, 1.85rem);
  font-weight: 700;
  letter-spacing: -.035em;
}

.form-subtitle {
  max-width: 600px;
  margin: 10px 0 22px;
  color: #728078;
  font-size: .88rem;
  line-height: 1.7;
}

.selected-position {
  display: flex;
  align-items: center;
  gap: 12px;
  margin: 0 0 22px;
  padding: 13px 15px;
  border: 1px solid #dce9cf;
  border-radius: 10px;
  background: #f5f9ef;
}

.selected-position-icon {
  display: grid;
  width: 38px;
  height: 38px;
  flex: 0 0 auto;
  place-items: center;
  border-radius: 9px;
  background: #e6f0d9;
  color: #527d32;
}

.selected-position > span:nth-child(2) {
  display: grid;
  min-width: 0;
  gap: 3px;
}

.selected-position small {
  color: #77914f;
  font-size: .62rem;
  font-weight: 800;
  letter-spacing: .1em;
}

.selected-position strong {
  overflow: hidden;
  color: #19332a;
  font-size: .87rem;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.selected-position a {
  margin-left: auto;
  color: #075b36;
  font-size: .75rem;
  font-weight: 700;
  text-decoration: none;
  white-space: nowrap;
}

.apply-form {
  gap: 17px;
}

.form-row {
  gap: 14px;
}

.form-group {
  gap: 7px;
}

.form-group label {
  color: #354c3f;
  font-size: .81rem;
  font-weight: 700;
}

.form-group input,
.form-group select,
.form-group textarea {
  padding: 12px 13px;
  border-color: #e0e7dc;
  border-radius: 8px;
  background-color: #fff;
  color: #273e32;
  font-size: .86rem;
}

.form-group input::placeholder,
.form-group textarea::placeholder {
  color: #a0aaa3;
}

.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus {
  border-color: #82a94a;
  box-shadow: 0 0 0 3px rgba(140, 197, 64, .15);
}

.file-upload-box {
  min-height: 130px;
  padding: 20px;
  border-color: #c8d8b8;
  background: #fafcf7;
}

.file-upload-box:focus-within {
  outline: 3px solid rgba(140, 197, 64, .2);
}

.upload-icon {
  color: #6d953e;
}

.upload-text {
  color: #53645a;
  font-size: .82rem;
}

.upload-text small {
  display: inline-block;
  margin-top: 5px;
  color: #89958b;
}

.form-actions {
  display: flex;
  align-items: center;
  gap: 16px;
}

.form-actions small {
  color: #849087;
  font-size: .7rem;
  line-height: 1.5;
}

.submit-button {
  min-height: 47px;
  gap: 18px;
  padding: 0 21px;
  border-radius: 8px;
  background: #075b36;
  font-size: .86rem;
}

.submit-button:hover:not(:disabled) {
  background: #087343;
}

.hr-info-card {
  padding: clamp(22px, 3vw, 32px);
  background: linear-gradient(150deg, #f3f8ec, #fff 75%);
}

.hr-info-card h2 {
  max-width: 340px;
  font-size: 1.6rem;
  line-height: 1.2;
}

.info-subtitle {
  margin: 11px 0 24px;
  color: #748078;
  font-size: .83rem;
  font-weight: 400;
  line-height: 1.7;
}

.benefit-list {
  gap: 19px;
  margin-bottom: 26px;
}

.benefit-list li {
  gap: 11px;
}

.benefit-icon {
  width: 36px;
  height: 36px;
  border-color: #e1ead7;
  color: #638e39;
}

.benefit-list strong {
  color: #31483b;
  font-size: .82rem;
}

.benefit-list p {
  color: #7a867e;
  font-size: .77rem;
  line-height: 1.6;
}

.hr-direct-box {
  padding: 16px;
  border-color: #e6ecdf;
  border-radius: 10px;
  color: #79857d;
  font-size: .78rem;
}

.hr-direct-box strong {
  margin-bottom: 7px;
  color: #31483b;
  font-size: .87rem;
}

.hr-direct-box a {
  color: #075b36;
}

@media (max-width: 960px) {
  .recruitment-hero-art {
    right: 4%;
    width: 270px;
  }

  .jobs-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .apply-grid {
    grid-template-columns: 1fr;
  }

  .hr-info-card {
    display: grid;
    grid-template-columns: 1fr 1fr;
    column-gap: 24px;
  }

  .hr-info-card > .section-kicker,
  .hr-info-card h2,
  .hr-info-card .info-subtitle {
    grid-column: 1;
  }

  .benefit-list {
    grid-column: 2;
    grid-row: 1 / span 3;
  }

  .hr-direct-box {
    grid-column: 1;
  }
}

@media (max-width: 600px) {
  .recruitment-page {
    padding-bottom: 4rem;
  }

  .recruitment-hero {
    min-height: 440px;
  }

  .recruitment-hero-inner,
  .recruitment-container {
    width: calc(100% - 32px);
  }

  .recruitment-hero-inner {
    padding: 50px 0;
  }

  .recruitment-hero h1 {
    font-size: clamp(2.65rem, 13vw, 4rem);
  }

  .recruitment-lead {
    max-width: 88%;
    font-size: .9rem;
  }

  .recruitment-hero-art {
    right: -100px;
    bottom: -105px;
    top: auto;
    width: 230px;
    transform: none;
  }

  .hero-art-label {
    font-size: .95rem;
  }

  .recruitment-container {
    gap: 3rem;
    padding-top: 48px;
  }

  .section-heading {
    align-items: flex-start;
  }

  .positions-count {
    padding: 6px 9px;
    font-size: .68rem;
    white-space: nowrap;
  }

  .jobs-grid {
    grid-template-columns: 1fr;
    gap: 13px;
  }

  .job-card {
    padding: 20px;
  }

  .job-title {
    min-height: auto;
  }

  .apply-form-card {
    padding: 22px 18px;
  }

  .form-row {
    grid-template-columns: 1fr;
  }

  .selected-position {
    align-items: flex-start;
    padding: 11px;
  }

  .job-detail-backdrop {
    padding: 10px;
  }

  .job-detail-modal {
    max-height: calc(100vh - 20px);
    padding: 20px 16px;
  }

  .job-detail-actions {
    flex-direction: column-reverse;
  }

  .job-detail-cancel,
  .job-detail-apply {
    width: 100%;
  }

  .selected-position a {
    padding-top: 10px;
  }

  .form-actions {
    align-items: stretch;
    flex-direction: column;
    gap: 8px;
  }

  .submit-button {
    width: 100%;
  }

  .hr-info-card {
    display: block;
  }
}
</style>    