/** Kiểm tra định dạng email cơ bản (có ký tự @ và tên miền). */
export function isValidEmail(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)
}

/**
 * Chuyển chuỗi tiếng Việt thành slug URL: bỏ dấu, đổi đ → d, chữ thường,
 * các ký tự khác chữ/số thành dấu gạch ngang.
 */
export function toSlug(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
}
