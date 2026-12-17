Title: Security hardening, image optimization, SEO and code cleanup

## Summary
Addresses the P0–P2 items from the website review: production security defaults, page weight, SEO, and dead/duplicated code. Also includes in-progress UI work (Arabic locale, hero, footer, certificates).

## Changes

### Security (backend)
- `application.properties` has no default DB password, JWT secret or upload dir; the app fails fast when they are missing. The previously committed JWT secret must not be reused.
- New `dev` profile (`application-dev.properties`) with local-only defaults; Swagger enabled only there.
- JWT lifetime 6 days → 8 hours.
- Per-IP rate limiting: login 10/15 min, contact and job applications 5/10 min (HTTP 429 + `Retry-After`).

### Performance
- 404 images resized/recompressed in place (834 MB → 92 MB) via `npm run optimize:images`; frontend build 584 MB → ~165 MB.

### SEO
- Per-route title/description in vi/en/zh/ar, canonical, hreflang (`?lang=vi|zh|ar`), Open Graph, `<html lang>`.
- Product / NewsArticle JSON-LD on detail pages; Organization JSON-LD in `index.html`.
- `robots.txt`, backend-generated `/sitemap.xml`, real 404 page (noindex).

### Cleanup
- `HomeView2` / `ProductsView2` / `ProductDetailView2` renamed to `HomeView` / `ProductsView` / `ProductDetailView`; old unused views removed. `/products2` routes redirect to `/products`.
- Shared `src/services/api.ts` replaces helpers duplicated in 11 files.
- Removed unused components, Vite template assets, TinyMCE, bootstrap 6 alpha, bcryptjs, PostgreSQL driver, unused `goContact` in QaWidget.
- GitHub Actions CI: frontend build + backend tests against MySQL.

### Merge note
`origin/main` was merged in; 9 backend upload images conflicted (add/add) and the optimized versions were kept.

## Deployment notes
- Production must set `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET` (new), `UPLOAD_DIR`; do **not** enable the `dev` profile.
- Local run: `SPRING_PROFILES_ACTIVE=dev`.
- Build frontend with `VITE_SITE_URL=https://chaugiangfood.com`; reverse-proxy `/sitemap.xml` to the backend; set `FORWARD_HEADERS_STRATEGY=framework` behind Nginx/Cloudflare.

## Testing
- Backend: 21/21 tests pass (incl. new rate limiter and sitemap tests).
- Frontend: `npm run build` (vue-tsc + vite) passes.
- Manually checked in browser: home, product list/detail, `/products2` redirects, news detail, 404, language switching.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
