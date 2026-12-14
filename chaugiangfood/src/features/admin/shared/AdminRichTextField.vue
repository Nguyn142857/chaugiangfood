<script setup lang="ts">
import { QuillEditor } from '@vueup/vue-quill'
import '@vueup/vue-quill/dist/vue-quill.snow.css'

defineProps<{
  label: string
  height: 'summary' | 'content'
  required?: boolean
}>()

const content = defineModel<string>({ required: true })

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
      v-model:content="content"
      content-type="html"
      theme="snow"
      class="rich-text-editor"
      :class="height === 'summary' ? 'summary-editor' : 'content-editor'"
      :aria-label="label"
      :toolbar="toolbar"
    />
  </div>
</template>
