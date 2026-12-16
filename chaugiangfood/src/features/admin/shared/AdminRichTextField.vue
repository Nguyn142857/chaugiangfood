<script setup lang="ts">
import { ref } from 'vue'
import { Quill, QuillEditor } from '@vueup/vue-quill'
import type QuillInstance from 'quill'
import type { Range as QuillRange } from 'quill'
import '@vueup/vue-quill/dist/vue-quill.snow.css'

const props = defineProps<{
  label: string
  height: 'summary' | 'content'
  required?: boolean
  uploadCroppedImage: (file: File) => Promise<string>
}>()

const content = defineModel<string>({ required: true })
const quill = ref<QuillInstance | null>(null)
const editorKey = ref(0)
const selectedImageIndex = ref<number | null>(null)
const selectedImage = ref<HTMLImageElement | null>(null)
const imageWidth = ref('')
const imageHeight = ref('')
const imageSizeError = ref('')
const cropOpen = ref(false)
const cropSource = ref('')
const cropPreview = ref<HTMLImageElement | null>(null)
const cropStage = ref<HTMLDivElement | null>(null)
const cropSelection = ref<{ left: number; top: number; width: number; height: number } | null>(null)
const cropDragStart = ref<{ x: number; y: number } | null>(null)
const cropUploading = ref(false)
const cropError = ref('')

function onEditorReady(instance: QuillInstance) {
  quill.value = instance
  instance.on('selection-change', updateSelectedImage)
}

function updateSelectedImage(range: QuillRange | null) {
  if (!range || !quill.value) return

  const [leaf] = quill.value.getLeaf(range.index)
  const image = leaf?.domNode
  if (!(image instanceof HTMLImageElement)) {
    selectedImageIndex.value = null
    selectedImage.value = null
    imageWidth.value = ''
    imageHeight.value = ''
    imageSizeError.value = ''
    return
  }

  selectedImageIndex.value = range.index
  selectedImage.value = image
  imageWidth.value = image.getAttribute('width') ?? ''
  imageHeight.value = image.getAttribute('height') ?? ''
  imageSizeError.value = ''
}

function onEditorClick(event: MouseEvent) {
  if (!quill.value || !(event.target instanceof Element)) return

  const image = event.target.closest('img')
  if (!(image instanceof HTMLImageElement)) return

  const blot = Quill.find(image)
  if (!blot || !('domNode' in blot)) return

  selectedImageIndex.value = quill.value.getIndex(blot)
  selectedImage.value = image
  imageWidth.value = image.getAttribute('width') ?? ''
  imageHeight.value = image.getAttribute('height') ?? ''
  imageSizeError.value = ''
}

function openCropper() {
  if (!selectedImage.value || selectedImageIndex.value === null) return

  cropSource.value = selectedImage.value.currentSrc || selectedImage.value.src
  cropSelection.value = null
  cropError.value = ''
  cropOpen.value = true
}

function initializeCropSelection() {
  cropSelection.value = { left: 10, top: 10, width: 80, height: 80 }
}

function onCropImageError() {
  cropError.value = 'Không thể tải ảnh để cắt.'
}

function cropPoint(event: PointerEvent) {
  const bounds = cropStage.value?.getBoundingClientRect()
  if (!bounds || !bounds.width || !bounds.height) return null

  return {
    x: Math.max(0, Math.min(1, (event.clientX - bounds.left) / bounds.width)),
    y: Math.max(0, Math.min(1, (event.clientY - bounds.top) / bounds.height))
  }
}

function startCropSelection(event: PointerEvent) {
  if (event.button !== 0) return
  const point = cropPoint(event)
  if (!point) return

  cropError.value = ''
  cropDragStart.value = point
  cropSelection.value = { left: point.x * 100, top: point.y * 100, width: 0, height: 0 }
  ;(event.currentTarget as HTMLDivElement).setPointerCapture(event.pointerId)
}

function updateCropSelection(event: PointerEvent) {
  if (!cropDragStart.value) return
  const point = cropPoint(event)
  if (!point) return

  const start = cropDragStart.value
  cropSelection.value = {
    left: Math.min(start.x, point.x) * 100,
    top: Math.min(start.y, point.y) * 100,
    width: Math.abs(point.x - start.x) * 100,
    height: Math.abs(point.y - start.y) * 100
  }
}

function stopCropSelection(event: PointerEvent) {
  updateCropSelection(event)
  cropDragStart.value = null
}

async function applyCrop() {
  const image = cropPreview.value
  const selection = cropSelection.value
  const index = selectedImageIndex.value
  const editor = quill.value
  const targetImage = selectedImage.value
  if (!image || !selection || index === null || !editor || !targetImage || cropUploading.value) return

  const sx = Math.round(selection.left / 100 * image.naturalWidth)
  const sy = Math.round(selection.top / 100 * image.naturalHeight)
  const sw = Math.round(selection.width / 100 * image.naturalWidth)
  const sh = Math.round(selection.height / 100 * image.naturalHeight)
  if (sw < 1 || sh < 1) {
    cropError.value = 'Kéo trên ảnh để chọn vùng cần giữ.'
    return
  }

  const canvas = document.createElement('canvas')
  canvas.width = sw
  canvas.height = sh
  const context = canvas.getContext('2d')
  if (!context) {
    cropError.value = 'Không thể xử lý ảnh này trên trình duyệt.'
    return
  }

  let blob: Blob | null
  try {
    context.drawImage(image, sx, sy, sw, sh, 0, 0, sw, sh)
    blob = await new Promise(resolve => canvas.toBlob(resolve, 'image/png'))
  } catch (error) {
    if (error instanceof DOMException && error.name === 'SecurityError') {
      cropError.value = 'Ảnh từ website khác không cho phép cắt. Hãy tải ảnh lên hệ thống trước.'
      return
    }
    cropError.value = error instanceof Error ? error.message : 'Không thể cắt ảnh.'
    return
  }

  if (!blob) {
    cropError.value = 'Không thể tạo ảnh đã cắt.'
    return
  }

  cropUploading.value = true
  cropError.value = ''
  try {
    const url = await props.uploadCroppedImage(new File([blob], 'cropped-article-image.png', { type: 'image/png' }))
    const width = String(imageWidth.value).trim()
    targetImage.setAttribute('src', url)
    if (width) targetImage.setAttribute('width', width)
    else targetImage.removeAttribute('width')
    targetImage.removeAttribute('height')
    content.value = editor.root.innerHTML
    selectedImage.value = null
    selectedImageIndex.value = null
    imageHeight.value = ''
    editorKey.value += 1
    cropOpen.value = false
  } catch (error) {
    cropError.value = error instanceof Error ? error.message : 'Không thể tải ảnh đã cắt lên.'
  } finally {
    cropUploading.value = false
  }
}

function applyImageSize() {
  if (!quill.value || selectedImageIndex.value === null) return

  const width = String(imageWidth.value).trim()
  const height = String(imageHeight.value).trim()
  const validDimension = (value: string) => value === '' || /^\d+$/.test(value) && Number(value) > 0 && Number(value) <= 4000

  if (!validDimension(width) || !validDimension(height)) {
    imageSizeError.value = 'Nhập kích thước từ 1 đến 4000 px hoặc để trống.'
    return
  }

  quill.value.formatText(selectedImageIndex.value, 1, {
    width: width || false,
    height: height || false
  }, 'user')
  imageSizeError.value = ''
}

const toolbar = [
  [{ font: [] }, { size: ['small', false, 'large', 'huge'] }],
  [{ header: [2, 3, false] }],
  ['bold', 'italic', 'underline', 'strike'],
  [{ color: [] }, { background: [] }],
  [{ script: 'sub' }, { script: 'super' }],
  [{ list: 'ordered' }, { list: 'bullet' }],
  [{ indent: '-1' }, { indent: '+1' }],
  [{ direction: 'rtl' }, { align: [] }],
  ['blockquote', 'code-block'],
  ['link', 'image'],
  ['clean']
]
</script>

<template>
  <div class="rich-text-field full-field">
    <span class="rich-text-label">
      {{ label }}
      <span v-if="required" class="required-mark">*</span>
    </span>
    <QuillEditor
      :key="editorKey"
      v-model:content="content"
      content-type="html"
      theme="snow"
      class="rich-text-editor"
      :class="height === 'summary' ? 'summary-editor' : 'content-editor'"
      :aria-label="label"
      :toolbar="toolbar"
      @ready="onEditorReady"
      @click="onEditorClick"
    />
    <div class="image-size-controls">
      <label>
        Rộng (px)
        <input v-model="imageWidth" type="number" min="1" max="4000" :disabled="selectedImageIndex === null">
      </label>
      <label>
        Cao (px)
        <input v-model="imageHeight" type="number" min="1" max="4000" :disabled="selectedImageIndex === null">
      </label>
      <button type="button" :disabled="selectedImageIndex === null" @click="applyImageSize">Áp dụng kích thước</button>
      <button type="button" :disabled="selectedImageIndex === null" @mousedown.prevent @click="openCropper">Cắt ảnh</button>
      <small v-if="selectedImageIndex === null">Chọn ảnh trong nội dung để chỉnh kích thước.</small>
      <small v-else>Để trống một chiều để ảnh tự co theo tỷ lệ gốc.</small>
      <small v-if="imageSizeError" class="image-size-error">{{ imageSizeError }}</small>
    </div>
    <div v-if="cropOpen" class="crop-backdrop" @click.self="cropOpen = false">
      <section class="crop-dialog" role="dialog" aria-modal="true" aria-labelledby="crop-dialog-title">
        <div class="crop-heading">
          <div>
            <h3 id="crop-dialog-title">Cắt ảnh trong bài viết</h3>
            <p>Kéo trên ảnh để chọn vùng cần giữ.</p>
          </div>
          <button type="button" aria-label="Đóng" @mousedown.prevent @click="cropOpen = false">×</button>
        </div>
        <div
          ref="cropStage"
          class="crop-stage"
          @pointerdown.prevent="startCropSelection"
          @pointermove="updateCropSelection"
          @pointerup="stopCropSelection"
          @pointercancel="stopCropSelection"
        >
          <img ref="cropPreview" :src="cropSource" alt="Ảnh đang cắt" @load="initializeCropSelection"
            @error="onCropImageError">
          <div v-if="cropSelection" class="crop-selection" :style="{
            left: `${cropSelection.left}%`,
            top: `${cropSelection.top}%`,
            width: `${cropSelection.width}%`,
            height: `${cropSelection.height}%`
          }" />
        </div>
        <p v-if="cropError" class="crop-error">{{ cropError }}</p>
        <div class="crop-actions">
          <button type="button" class="crop-cancel" :disabled="cropUploading" @mousedown.prevent @click="cropOpen = false">Hủy</button>
          <button type="button" class="crop-apply" :disabled="cropUploading || !cropSelection" @mousedown.prevent @click="applyCrop">
            {{ cropUploading ? 'Đang tải ảnh...' : 'Cắt và thay ảnh' }}
          </button>
        </div>
      </section>
    </div>
  </div>
</template>

<style scoped>
.image-size-controls {
  display: flex;
  align-items: end;
  flex-wrap: wrap;
  gap: 8px;
  color: #526357;
  font-size: 11px;
}

.image-size-controls label {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.image-size-controls input {
  width: 82px;
  padding: 6px 8px;
  border: 1px solid #dfe8e1;
  border-radius: 7px;
  color: #24352b;
  font: inherit;
}

.image-size-controls button {
  min-height: 31px;
  padding: 0 10px;
  border: 1px solid #dce5df;
  border-radius: 7px;
  background: #f7faf7;
  color: #177244;
  font: inherit;
  font-weight: 700;
  cursor: pointer;
}

.image-size-controls button:not(:disabled):hover,
.crop-apply:hover {
  background: #eaf5ed;
}

.image-size-controls button:disabled,
.image-size-controls input:disabled {
  opacity: .5;
  cursor: not-allowed;
}

.image-size-controls small {
  color: #829087;
}

.image-size-controls .image-size-error {
  color: #ac5148;
}

.crop-backdrop {
  position: fixed;
  z-index: 50;
  inset: 0;
  display: grid;
  place-items: center;
  padding: 20px;
  background: #10251a99;
}

.crop-dialog {
  width: min(100%, 760px);
  max-height: calc(100vh - 40px);
  overflow: auto;
  padding: 20px;
  border-radius: 14px;
  background: #fff;
  box-shadow: 0 20px 70px #10251a55;
}

.crop-heading,
.crop-actions {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
}

.crop-heading h3 {
  margin: 0;
  color: #21392a;
  font-size: 16px;
}

.crop-heading p {
  margin: 5px 0 0;
  color: #829087;
  font-size: 12px;
}

.crop-heading > button {
  width: 32px;
  height: 32px;
  border: 0;
  border-radius: 8px;
  background: #f1f5f2;
  color: #68786d;
  font-size: 22px;
  cursor: pointer;
}

.crop-stage {
  position: relative;
  display: inline-block;
  max-width: 100%;
  margin: 16px auto;
  overflow: hidden;
  cursor: crosshair;
  line-height: 0;
  touch-action: none;
  user-select: none;
}

.crop-stage img {
  display: block;
  max-width: 100%;
  max-height: min(60vh, 560px);
  pointer-events: none;
}

.crop-selection {
  position: absolute;
  border: 2px solid #fff;
  box-shadow: 0 0 0 9999px #10251a88;
  pointer-events: none;
}

.crop-error {
  margin: 0 0 12px;
  color: #ac5148;
  font-size: 12px;
}

.crop-actions {
  justify-content: flex-end;
  padding-top: 12px;
  border-top: 1px solid #edf1ee;
}

.crop-actions button {
  min-height: 36px;
  padding: 0 13px;
  border: 1px solid #dce5df;
  border-radius: 8px;
  background: #fff;
  color: #43574b;
  font: inherit;
  font-size: 12px;
  font-weight: 700;
  cursor: pointer;
}

.crop-actions .crop-apply {
  border-color: #08733c;
  background: #08733c;
  color: #fff;
}

.crop-actions button:disabled {
  opacity: .6;
  cursor: not-allowed;
}
</style>
