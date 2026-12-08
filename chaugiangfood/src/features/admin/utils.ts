export function formatDate(value?: string) {
  if (!value) return '—'
  return new Intl.DateTimeFormat('vi-VN', { dateStyle: 'medium' }).format(new Date(value))
}

export function statusLabel(status: string) {
  const labels: Record<string, string> = {
    DRAFT: 'Bản nháp', ACTIVE: 'Đang bán', INACTIVE: 'Tạm ẩn', OUT_OF_STOCK: 'Hết hàng',
    PUBLISHED: 'Đã đăng', ARCHIVED: 'Đã lưu trữ', OPEN: 'Đang mở', CLOSED: 'Đã đóng',
    NEW: 'Mới', REVIEWING: 'Đang xem', INTERVIEW: 'Phỏng vấn', ACCEPTED: 'Đã nhận',
    REJECTED: 'Từ chối', WITHDRAWN: 'Đã rút', UNANSWERED: 'Chưa trả lời',
    PROCESSING: 'Đang xử lý', ANSWERED: 'Đã phản hồi'
  }
  return labels[status] || status
}
