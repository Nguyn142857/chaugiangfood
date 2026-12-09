import { ref } from 'vue'

export type GoogleTranslateLanguage = 'vi' | 'en' | 'zh-CN'

interface TranslationResponse {
  translations: string[]
}

interface ApiErrorResponse {
  error?: string
}

const apiBaseUrl = (import.meta.env.VITE_API_BASE_URL || '').replace(/\/$/, '')
const originalText = new Map<Text, string>()
const translatedText = new Map<Text, string>()
const translationCache = new Map<string, string>()
const pendingNodes = new Set<Text>()

export const translationError = ref('')

let targetLanguage: GoogleTranslateLanguage | null = null
let generation = 0
let observer: MutationObserver | null = null
let translationScheduled = false
let translationInProgress = false

function isTranslatable(node: Text) {
  const text = node.nodeValue || ''
  const parent = node.parentElement
  if (!parent || !text.trim() || !/[A-Za-z\u00C0-\u024F\u4E00-\u9FFF]/.test(text)) return false
  return !parent.closest(
    'script,style,noscript,svg,code,pre,textarea,input,select,[contenteditable="true"],[translate="no"],.bi,.fa,.material-icons'
  )
}

function rememberNode(node: Text) {
  if (!isTranslatable(node)) return

  const value = node.nodeValue || ''
  const previousTranslation = translatedText.get(node)
  if (previousTranslation === value) return

  originalText.set(node, value)
  translatedText.delete(node)
  pendingNodes.add(node)
}

function scanNode(node: Node) {
  if (node.nodeType === Node.TEXT_NODE) {
    rememberNode(node as Text)
    return
  }

  const walker = document.createTreeWalker(node, NodeFilter.SHOW_TEXT)
  let textNode: Node | null
  while ((textNode = walker.nextNode())) rememberNode(textNode as Text)
}

function scheduleTranslation() {
  if (
    translationScheduled ||
    targetLanguage === null ||
    targetLanguage === 'vi' ||
    translationError.value
  ) return
  translationScheduled = true
  window.setTimeout(() => {
    translationScheduled = false
    void translatePendingNodes()
  }, 120)
}

function startObserver() {
  if (observer || !document.body) return

  observer = new MutationObserver((mutations) => {
    for (const mutation of mutations) {
      if (mutation.type === 'characterData' && mutation.target instanceof Text) {
        rememberNode(mutation.target)
      } else {
        mutation.addedNodes.forEach(scanNode)
      }
    }
    pruneDetachedNodes()
    scheduleTranslation()
  })

  observer.observe(document.body, {
    childList: true,
    characterData: true,
    subtree: true
  })
}

function pruneDetachedNodes() {
  for (const node of originalText.keys()) {
    if (!node.isConnected) {
      originalText.delete(node)
      translatedText.delete(node)
      pendingNodes.delete(node)
    }
  }
}

function applyTranslation(node: Text, source: string, translated: string, currentGeneration: number) {
  if (
    currentGeneration !== generation ||
    !node.isConnected ||
    node.nodeValue !== source
  ) return

  const leadingWhitespace = source.match(/^\s*/)?.[0] || ''
  const trailingWhitespace = source.match(/\s*$/)?.[0] || ''
  const result = `${leadingWhitespace}${translated.trim()}${trailingWhitespace}`
  translatedText.set(node, result)
  node.nodeValue = result
}

async function translatePendingNodes() {
  if (translationInProgress || !targetLanguage || targetLanguage === 'vi') return
  translationInProgress = true

  try {
    while (pendingNodes.size) {
      const currentGeneration = generation
      const batch: Array<{ node: Text; source: string; text: string }> = []
      let characterCount = 0

      for (const node of pendingNodes) {
        pendingNodes.delete(node)
        if (!node.isConnected || !isTranslatable(node)) continue

        const source = originalText.get(node) || node.nodeValue || ''
        const text = source.trim()
        if (!text) continue
        if (text.length > 25000) {
          translationError.value = 'A text section is too long to translate.'
          pendingNodes.clear()
          return
        }

        const cacheKey = `${targetLanguage}\u0000${text}`
        const cached = translationCache.get(cacheKey)
        if (cached !== undefined) {
          applyTranslation(node, source, cached, currentGeneration)
          continue
        }

        if (batch.length >= 100 || characterCount + text.length > 25000) {
          pendingNodes.add(node)
          break
        }

        batch.push({ node, source, text })
        characterCount += text.length
      }

      if (!batch.length) continue

      const response = await fetch(`${apiBaseUrl}/api/translations`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          texts: batch.map((item) => item.text),
          targetLanguage
        })
      })

      if (!response.ok) {
        const errorBody = await response.json().catch(() => ({})) as ApiErrorResponse
        throw new Error(errorBody.error || 'Google Translate is unavailable. Check the translation API configuration.')
      }

      const result = await response.json() as TranslationResponse
      if (!Array.isArray(result.translations) || result.translations.length !== batch.length) {
        throw new Error('Google Translate returned an invalid response.')
      }

      batch.forEach((item, index) => {
        const translated = result.translations[index]
        translationCache.set(`${targetLanguage}\u0000${item.text}`, translated)
        applyTranslation(item.node, item.source, translated, currentGeneration)
      })
    }
  } catch (error) {
    translationError.value = error instanceof Error
      ? error.message
      : 'Google Translate is unavailable. Please try again later.'
    pendingNodes.clear()
  } finally {
    translationInProgress = false
    if (pendingNodes.size && !translationError.value) {
      scheduleTranslation()
    }
  }
}

export async function translateDocument(language: GoogleTranslateLanguage) {
  startObserver()
  const retryAfterError = Boolean(translationError.value)
  translationError.value = ''

  if (targetLanguage !== language) {
    targetLanguage = language
    generation += 1
    pendingNodes.clear()

    if (language === 'vi') {
      for (const [node, source] of originalText) {
        if (node.isConnected && translatedText.has(node)) {
          node.nodeValue = source
          translatedText.delete(node)
        }
      }
      return
    }

    for (const [node, source] of originalText) {
      if (node.isConnected && translatedText.has(node)) {
        node.nodeValue = source
        translatedText.delete(node)
      }
    }
    scanNode(document.body)
  } else if (retryAfterError && language !== 'vi') {
    scanNode(document.body)
  }

  scheduleTranslation()
}
