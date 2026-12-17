const revealSelector = [
  'main:not(.admin-page) > section',
  'main:not(.admin-page) > header',
  'main:not(.admin-page) .hero-content',
  'main:not(.admin-page) .section-heading',
  'main:not(.admin-page) .content-section',
  'main:not(.admin-page) .story-section',
  'main:not(.admin-page) .profile-section',
  'main:not(.admin-page) .products-section',
  'main:not(.admin-page) .category-card',
  'main:not(.admin-page) .credential-book-img',
  'main:not(.admin-page) .global-brands-img',
  'main:not(.admin-page) .stat-item',
  'main:not(.admin-page) .slide-item',
  'main:not(.admin-page) .cg-pillar-item',
  'main:not(.admin-page) .step-item',
  'main:not(.admin-page) .collage-item',
  'main:not(.admin-page) .news-spotlight',
  'main:not(.admin-page) .news-card',
  'main:not(.admin-page) .recommended-card',
  'main:not(.admin-page) .sidebar-card',
  'main:not(.admin-page) .product-card',
  'main:not(.admin-page) .product-item',
  'main:not(.admin-page) .detail-image',
  'main:not(.admin-page) .specs-panel',
  'main:not(.admin-page) .related-item',
  'main:not(.admin-page) .why-card',
  'main:not(.admin-page) .job-card',
  'main:not(.admin-page) .apply-form-card',
  'main:not(.admin-page) .hr-info-card',
  'main:not(.admin-page) .job-detail-section',
  'main:not(.admin-page) .contact-form-card',
  'main:not(.admin-page) .contact-info-card',
  'main:not(.admin-page) .map-card',
  'main:not(.admin-page) .detail-section',
  'main:not(.admin-page) .related-section',
  'main:not(.admin-page) .gallery-col',
  'main:not(.admin-page) .director-media',
  'main:not(.admin-page) .video-card'
].join(',')

const reducedMotionQuery = window.matchMedia('(prefers-reduced-motion: reduce)')

function getRevealVariant(element: Element) {
  if (element.matches('.gallery-col, .director-media, .detail-image, .credential-book-img, .global-brands-img')) return 'left'
  if (element.matches('.about-copy, .contact-form-card, .contact-info-card, .map-card, .apply-form-card')) return 'right'
  if (element.matches('.category-card, .product-card, .product-item, .news-card, .recommended-card, .news-spotlight, .why-card, .job-card, .cg-pillar-item, .stat-item, .slide-item, .step-item')) return 'scale'
  return 'up'
}

function prepareRevealElements(root: ParentNode) {
  root.querySelectorAll<HTMLElement>(revealSelector).forEach((element) => {
    if (element.dataset.motionReveal === 'ready') return

    element.dataset.motionReveal = 'ready'
    element.dataset.motionVariant = getRevealVariant(element)

    const siblings = Array.from(element.parentElement?.children ?? [])
      .filter((sibling) => sibling.matches(revealSelector))
    const index = Math.max(0, siblings.indexOf(element))
    element.style.setProperty('--reveal-index', String(Math.min(index, 5)))
  })
}

export function setupRevealAnimations() {
  if (reducedMotionQuery.matches || !('IntersectionObserver' in window)) return

  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return
        entry.target.classList.add('motion-visible')
        observer.unobserve(entry.target)
      })
    },
    {
      rootMargin: '0px 0px -8% 0px',
      threshold: 0.08
    }
  )

  const observePreparedElements = () => {
    prepareRevealElements(document)
    document.querySelectorAll<HTMLElement>('[data-motion-reveal="ready"]:not(.motion-visible)')
      .forEach((element) => observer.observe(element))
  }

  const mutationObserver = new MutationObserver(observePreparedElements)
  mutationObserver.observe(document.getElementById('app') ?? document.body, {
    childList: true,
    subtree: true
  })

  observePreparedElements()
}
