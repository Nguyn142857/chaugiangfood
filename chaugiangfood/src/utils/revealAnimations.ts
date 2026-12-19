/*
 * Hệ thống hiệu ứng xuất hiện khi cuộn (scroll reveal) cho toàn site (trừ trang admin).
 *
 * Các kiểu hiệu ứng (data-motion-variant), CSS nằm trong style.css:
 *   fade    – khối bao lớn (section…): chỉ hiện dần, để phần tử con tự chuyển động
 *   heading – tiêu đề h1/h2: chữ trồi lên từ sau một "mặt nạ"
 *   mask    – ảnh/video: mở dần từ dưới lên, ảnh bên trong thu nhẹ từ zoom về 100%
 *   up      – khối nội dung: trồi lên + hiện dần
 *   left / right – trượt vào từ trái / phải
 *   scale   – thẻ (card): trồi lên + phóng nhẹ
 *
 * Thứ tự trễ (stagger) được tính theo nhóm phần tử cùng lọt vào màn hình một lúc,
 * nên lưới thẻ luôn hiện lần lượt từ trái sang phải, trên xuống dưới.
 * Khi hiệu ứng chạy xong, thuộc tính được đổi sang "done" để trả lại toàn bộ
 * transition/hover gốc của component.
 */

type RevealVariant = 'fade' | 'heading' | 'mask' | 'up' | 'left' | 'right' | 'scale'

const scope = 'main:not(.admin-page)'

const variantSelectors: Record<RevealVariant, string[]> = {
  fade: [
    '> section',
    '> header',
    '.content-section',
    '.story-section',
    '.profile-section',
    '.products-section',
    '.detail-section',
    '.related-section',
    '.job-detail-section'
  ],
  mask: [
    '.gallery-col > img',
    '.director-media',
    '.detail-image',
    '.credential-book-img',
    '.global-brands-img',
    '.video-card'
  ],
  left: [],
  right: [
    '.contact-form-card',
    '.contact-info-card',
    '.map-card',
    '.apply-form-card'
  ],
  scale: [
    '.category-card',
    '.product-card',
    '.product-item',
    '.news-card',
    '.recommended-card',
    '.news-spotlight',
    '.why-card',
    '.job-card',
    '.cg-pillar-item',
    '.stat-item',
    '.slide-item',
    '.step-item',
    '.collage-item',
    '.related-item'
  ],
  up: [
    '.hero-content',
    '.section-heading',
    '.specs-panel',
    '.sidebar-card',
    '.hr-info-card',
    '.eyebrow',
    '.about-copy > p',
    '.director-copy > p',
    '.founder-quote-box'
  ],
  heading: ['section h1', 'section h2']
}

// Thứ tự kiểm tra: kiểu cụ thể trước, "fade" (khối bao) và "heading" sau cùng
const variantOrder: RevealVariant[] = ['mask', 'left', 'right', 'scale', 'up', 'fade', 'heading']

const scoped = (selectors: string[]) =>
  selectors.map((selector) => `${scope} ${selector}`).join(',')

const compiledSelectors = variantOrder
  .filter((variant) => variantSelectors[variant].length > 0)
  .map((variant) => ({ variant, selector: scoped(variantSelectors[variant]) }))

const revealSelector = compiledSelectors.map(({ selector }) => selector).join(',')

const STAGGER_MS = 90
const MAX_STAGGER_STEPS = 7
// Thời gian dài nhất của một hiệu ứng (khớp với style.css), cộng thêm khoảng đệm
const SETTLE_MS = 1500

const reducedMotionQuery = window.matchMedia('(prefers-reduced-motion: reduce)')

function getRevealVariant(element: Element): RevealVariant {
  return compiledSelectors.find(({ selector }) => element.matches(selector))?.variant ?? 'up'
}

/**
 * Bỏ qua phần tử nằm trong một phần tử khác đang có chuyển động (không phải "fade"),
 * tránh hiệu ứng chồng hiệu ứng (vd. tiêu đề bên trong thẻ card).
 */
function isInsideMovingReveal(element: HTMLElement) {
  return Boolean(
    element.parentElement?.closest('[data-motion-reveal]:not([data-motion-variant="fade"])')
  )
}

function prepareRevealElements(root: ParentNode) {
  root.querySelectorAll<HTMLElement>(revealSelector).forEach((element) => {
    if (element.dataset.motionReveal) return
    if (element.closest('.admin-page, [data-motion="off"]')) return
    if (isInsideMovingReveal(element)) {
      element.dataset.motionReveal = 'skip'
      return
    }

    element.dataset.motionReveal = 'ready'
    element.dataset.motionVariant = getRevealVariant(element)
  })
}

function finishReveal(element: HTMLElement) {
  element.dataset.motionReveal = 'done'
  element.style.removeProperty('--reveal-delay')
}

export function setupRevealAnimations() {
  if (reducedMotionQuery.matches || !('IntersectionObserver' in window)) return

  const observer = new IntersectionObserver(
    (entries) => {
      const entering = entries
        .filter((entry) => entry.isIntersecting)
        .sort((a, b) => {
          const rowDiff = a.boundingClientRect.top - b.boundingClientRect.top
          // Cùng một hàng (lệch dưới 24px) thì xếp từ trái sang phải
          return Math.abs(rowDiff) > 24 ? rowDiff : a.boundingClientRect.left - b.boundingClientRect.left
        })

      let step = 0
      entering.forEach((entry) => {
        const element = entry.target as HTMLElement
        observer.unobserve(element)

        const isContainer = element.dataset.motionVariant === 'fade'
        const delay = isContainer ? 0 : Math.min(step, MAX_STAGGER_STEPS) * STAGGER_MS
        if (!isContainer) step += 1

        element.style.setProperty('--reveal-delay', `${delay}ms`)
        element.classList.add('motion-visible')
        window.setTimeout(() => finishReveal(element), delay + SETTLE_MS)
      })
    },
    {
      // threshold 0: khối rất cao (cao hơn nhiều lần màn hình) vẫn luôn được kích hoạt
      rootMargin: '0px 0px -10% 0px',
      threshold: 0
    }
  )

  let scheduled = false
  const observePreparedElements = () => {
    scheduled = false
    prepareRevealElements(document)
    document
      .querySelectorAll<HTMLElement>('[data-motion-reveal="ready"]:not(.motion-visible)')
      .forEach((element) => observer.observe(element))
  }

  // Gộp nhiều thay đổi DOM liên tiếp thành một lần quét. Dùng microtask (không dùng
  // requestAnimationFrame) để phần tử được ẩn TRƯỚC lần vẽ đầu tiên, tránh nháy hình.
  const scheduleScan = () => {
    if (scheduled) return
    scheduled = true
    queueMicrotask(observePreparedElements)
  }

  const mutationObserver = new MutationObserver(scheduleScan)
  mutationObserver.observe(document.getElementById('app') ?? document.body, {
    childList: true,
    subtree: true
  })

  observePreparedElements()
}
