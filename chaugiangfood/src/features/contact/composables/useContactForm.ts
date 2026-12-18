import { reactive, ref } from 'vue'
import { useRoute } from 'vue-router'
import { submitContact } from '../../../services/contacts'
import { isValidEmail } from '../../../utils/validation'

/** Loại yêu cầu được chọn sẵn khi mở form hoặc sau khi gửi thành công. */
export const DEFAULT_INQUIRY_TYPE = 'OEM / ODM Private Label'

export interface ContactForm {
  fullName: string
  companyName: string
  email: string
  phone: string
  inquiryType: string
  message: string
}

export interface UseContactFormOptions {
  /**
   * Trang gửi liên hệ, lưu kèm yêu cầu để biết khách gửi từ đâu.
   * Bỏ trống thì tự lấy đường dẫn trang hiện tại lúc bấm gửi (ví dụ `/`, `/products`).
   */
  sourcePage?: string
}

function createEmptyForm(): ContactForm {
  return {
    fullName: '',
    companyName: '',
    email: '',
    phone: '',
    inquiryType: DEFAULT_INQUIRY_TYPE,
    message: ''
  }
}

/** Ghép tên công ty, loại yêu cầu và lời nhắn thành nội dung gửi về backend. */
function buildSupportInfo(form: ContactForm): string {
  const companyName = form.companyName.trim()
  return [
    companyName ? `Company / Brand: ${companyName}` : '',
    `Inquiry type: ${form.inquiryType}`,
    form.message.trim()
  ]
    .filter(Boolean)
    .join('\n\n')
}

/** Trả về thông báo lỗi kiểm tra dữ liệu, hoặc chuỗi rỗng nếu hợp lệ. */
function validate(form: ContactForm): string {
  if (!form.fullName.trim() || !form.phone.trim() || !form.email.trim() || !form.message.trim()) {
    return 'Vui lòng nhập họ tên, số điện thoại, email và nội dung lời nhắn.'
  }
  if (!isValidEmail(form.email.trim())) {
    return 'Vui lòng nhập địa chỉ email hợp lệ.'
  }
  return ''
}

function toErrorMessage(error: unknown): string {
  if (error instanceof TypeError) {
    return 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra backend và thử lại.'
  }
  if (error instanceof Error) {
    return error.message
  }
  return 'Không thể gửi lời nhắn lúc này. Vui lòng thử lại sau.'
}

/**
 * Trạng thái và xử lý gửi form liên hệ, dùng chung cho trang Liên hệ
 * và khối form liên hệ đặt ở cuối nhiều trang khác (ContactBackground, ContactBackground2).
 */
export function useContactForm(options: UseContactFormOptions = {}) {
  const route = useRoute()

  const form = reactive<ContactForm>(createEmptyForm())
  const submitting = ref(false)
  const submitted = ref(false)
  const submissionId = ref<number | null>(null)
  const errorMessage = ref('')

  function resetForm() {
    Object.assign(form, createEmptyForm())
  }

  async function handleSubmit() {
    errorMessage.value = ''
    submitted.value = false
    submissionId.value = null

    const validationError = validate(form)
    if (validationError) {
      errorMessage.value = validationError
      return
    }

    submitting.value = true
    try {
      const result = await submitContact({
        fullName: form.fullName.trim(),
        phone: form.phone.trim(),
        email: form.email.trim(),
        subject: form.inquiryType,
        supportInfo: buildSupportInfo(form),
        sourcePage: options.sourcePage ?? route.path
      })
      if (typeof result.id !== 'number' || !Number.isInteger(result.id)) {
        throw new Error('Máy chủ chưa xác nhận mã liên hệ. Vui lòng liên hệ trực tiếp với chúng tôi.')
      }

      submitted.value = true
      submissionId.value = result.id
      resetForm()
    } catch (error) {
      errorMessage.value = toErrorMessage(error)
    } finally {
      submitting.value = false
    }
  }

  return { form, submitting, submitted, submissionId, errorMessage, handleSubmit }
}
