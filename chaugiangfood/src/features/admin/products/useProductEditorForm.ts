import { watch, type Ref } from 'vue'
import { toSlug } from '../../../utils/validation'
import type { ProductEditorForm } from '../shared/form-types'
import type { ProductCategoryOption } from '../shared/types'

/**
 * Xử lý dữ liệu của form sửa/thêm sản phẩm trong trang quản trị:
 * tự sinh slug từ tên, quản lý danh mục (thêm, xóa, chọn danh mục chính) và ảnh.
 */
export function useProductEditorForm(
  form: Ref<ProductEditorForm>,
  categoryOptions: () => ProductCategoryOption[]
) {
  // Sản phẩm mới (id = 0): slug tự cập nhật theo tên, trừ khi người dùng đã tự sửa slug
  let previousName = ''
  watch(() => form.value.name, (name) => {
    if (form.value.id === 0) {
      const previousSlug = toSlug(previousName)
      if (!form.value.slug || form.value.slug === previousSlug) {
        form.value.slug = toSlug(name)
      }
    }
    previousName = name
  })

  function removeAdditionalImage(index: number) {
    form.value.additionalImageUrls.splice(index, 1)
  }

  function removeThumbnailImage() {
    form.value.thumbnailUrl = ''
  }

  function addCategory() {
    form.value.categories.push({
      categoryId: null,
      categoryName: '',
      categoryNameEn: '',
      isPrimary: form.value.categories.length === 0
    })
  }

  function setCategoryNames(categoryId: number | null, index: number) {
    const option = categoryOptions().find((item) => item.id === categoryId)
    const category = form.value.categories[index]
    if (!category || !option) return

    category.categoryName = option.name
    category.categoryNameEn = option.nameEn || ''
  }

  function setPrimaryCategory(index: number) {
    form.value.categories.forEach((category, categoryIndex) => {
      category.isPrimary = categoryIndex === index
    })
  }

  /** Xóa danh mục; nếu xóa đúng danh mục chính thì danh mục đầu tiên còn lại thành danh mục chính. */
  function removeCategory(index: number) {
    const [removed] = form.value.categories.splice(index, 1)
    if (removed?.isPrimary && form.value.categories.length) {
      form.value.categories[0].isPrimary = true
    }
  }

  return {
    removeAdditionalImage,
    removeThumbnailImage,
    addCategory,
    setCategoryNames,
    setPrimaryCategory,
    removeCategory
  }
}
