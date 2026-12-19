import { watch } from 'vue'
import { toSlug } from '../../../utils/validation'

/**
 * Tự sinh slug theo tên / tiêu đề trong form admin.
 *
 * - Bản ghi mới: slug luôn chạy theo tên, cho đến khi người dùng tự sửa slug khác đi.
 * - Bản ghi đã có: giữ nguyên slug (đổi slug làm hỏng link cũ và SEO); chỉ tự điền lại khi ô slug bị xóa trống.
 *
 * Trả về `normalizeSlug` để gắn vào sự kiện blur của ô slug: chuẩn hóa slug người dùng tự gõ,
 * và nếu để trống thì lấy lại theo tên.
 */
export function useAutoSlug(options: {
  source: () => string
  getSlug: () => string
  setSlug: (slug: string) => void
  isNew: () => boolean
}) {
  let previousSource = options.source() || ''

  watch(options.source, (value) => {
    const current = options.getSlug()
    const followsSource = !current || current === toSlug(previousSource)
    if (followsSource && (options.isNew() || !current)) {
      options.setSlug(toSlug(value || ''))
    }
    previousSource = value || ''
  })

  function normalizeSlug() {
    const typed = toSlug(options.getSlug() || '')
    options.setSlug(typed || toSlug(options.source() || ''))
  }

  return { normalizeSlug }
}
