<script setup lang="ts">
import CGlogo from '../../assets/logo.png'
import FTbgimg from '../../assets/social image - square/CGF product có bệ4.png'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()
</script>

<template>
  <footer class="cg-footer position-relative" :style="{ backgroundImage: `url('${FTbgimg}')` }">
    <!-- Lớp phủ nền trên màn hình nhỏ để chữ luôn rõ trên ảnh -->
    <div class="cg-footer-overlay"></div>

    <!-- Nội dung chính dồn về bên trái, chừa trống vùng ảnh sản phẩm bên phải -->
    <div class="container cg-footer-content position-relative z-1">
      <div class="row gy-4 justify-content-start">
        <div class="col-12 col-lg-7 cg-footer-main-column text-start">
          <img :src="CGlogo" class="cg-footer-logo mb-3" alt="Chau Giang Food Logo" />
          <h2 class="cg-company-name mb-4">
            Chau Giang Food Processing Trade
          </h2>

          <!-- Contact Information -->
          <ul class="cg-info-list list-unstyled d-flex flex-column mb-4">
            <li class="cg-info-item d-flex align-items-start">
              <span class="cg-info-icon" aria-hidden="true">
                <i class="bi bi-geo-alt-fill"></i>
              </span>
              <a
                href="https://maps.app.goo.gl/BZ3Sbkngh3mUtWuu8"
                target="_blank"
                rel="noopener noreferrer"
                class="cg-info-text"
              >
                Factory Block 1, Lot C1-1/X6-X7, Road D4, Tan Phu Trung Industrial Park, Cu Chi District, HCMC,
                VietNam
              </a>
            </li>

            <li class="cg-info-item d-flex align-items-start">
              <span class="cg-info-icon" aria-hidden="true">
                <i class="bi bi-geo-alt-fill"></i>
              </span>
              <a
                href="https://maps.app.goo.gl/BZ3Sbkngh3mUtWuu8"
                target="_blank"
                rel="noopener noreferrer"
                class="cg-info-text"
              >
                Lô A5-6, Đường D2, Khu A5, Quốc lộ 22, xã Tân Phú Trung, huyện Củ Chi, TP.HCM, VietNam
              </a>
            </li>

            <li class="cg-info-item d-flex align-items-center">
              <span class="cg-info-icon" aria-hidden="true">
                <i class="bi bi-envelope-fill"></i>
              </span>
              <a href="mailto:chaugiangfood@gmail.com" class="cg-info-text">
                chaugiangfood@gmail.com
              </a>
            </li>

            <li class="cg-info-item d-flex align-items-center">
              <span class="cg-info-icon" aria-hidden="true">
                <i class="bi bi-globe2"></i>
              </span>
              <a href="https://chaugiangfood.com" target="_blank" rel="noopener noreferrer" class="cg-info-text">
                chaugiangfood.com
              </a>
            </li>

            <li class="cg-info-item d-flex align-items-start">
              <span class="cg-info-icon" aria-hidden="true">
                <i class="bi bi-telephone-fill"></i>
              </span>
              <div class="d-flex flex-column gap-1">
                <a href="tel:+84903722771" class="cg-info-text">
                  +(84) 903 722 771 <span class="cg-phone-note">(Mrs. Tứ)</span>
                </a>
                <a href="tel:+84353960786" class="cg-info-text">
                  +(84) 353 960 786 <span class="cg-phone-note">(Mr. Gray)</span>
                </a>
              </div>
            </li>
          </ul>

          <!-- Social Links -->
          <div class="cg-social-list d-flex align-items-center flex-wrap">
            <a
              href="https://www.facebook.com/chaugiangfood.com.vn/"
              target="_blank"
              rel="noopener noreferrer"
              class="cg-social-btn"
              aria-label="Facebook"
            >
              <img src="../../assets/social image - square/Facebook.png" alt="Facebook" />
            </a>
            <a
              href="https://www.pinterest.com/cgbeverage/"
              target="_blank"
              rel="noopener noreferrer"
              class="cg-social-btn"
              aria-label="Pinterest"
            >
              <img src="../../assets/social image - square/Pinterest.png" alt="Pinterest" />
            </a>
            <a
              href="https://www.youtube.com/@chaugiangbeverage"
              target="_blank"
              rel="noopener noreferrer"
              class="cg-social-btn"
              aria-label="YouTube"
            >
              <img src="../../assets/social image - square/Youtube.png" alt="YouTube" />
            </a>
            <a
              href="https://www.linkedin.com/company/chau-giang-co-ltd/"
              target="_blank"
              rel="noopener noreferrer"
              class="cg-social-btn"
              aria-label="LinkedIn"
            >
              <img src="../../assets/social image - square/Linkedin.png" alt="LinkedIn" />
            </a>
          </div>
        </div>
      </div>

      <nav class="cg-quick-links-box position-relative z-1" aria-label="Footer navigation">
        <ul class="cg-quick-links-list list-unstyled d-flex flex-wrap mb-0">
          <li><router-link class="cg-nav-link" to="/">{{ t('nav.home') }}</router-link></li>
          <li><router-link class="cg-nav-link" to="/about">{{ t('nav.about') }}</router-link></li>
          <li><router-link class="cg-nav-link" to="/products">{{ t('nav.products') }}</router-link></li>
          <!-- <li><router-link class="cg-nav-link" to="/certificate">{{ t('nav.certificate') }}</router-link></li> -->
          <li><router-link class="cg-nav-link" to="/contact">{{ t('nav.contact') }}</router-link></li>
        </ul>
      </nav>
    </div>

    <!-- Bottom Copyright nằm dưới cùng -->
    <!-- <div class="cg-footer-bottom position-relative z-2 py-3">
      <div class="container d-flex flex-column flex-md-row justify-content-between align-items-center gap-2 text-center text-md-start">
        <p class="mb-0 small cg-bottom-text">
          © {{ new Date().getFullYear() }} <strong>Chau Giang Food Processing Trade Co., Ltd.</strong>
          {{ t('footer.rights') }}
        </p>
        <span class="small cg-bottom-badge">
          {{ t('footer.badge') }}
        </span>
      </div>
    </div> -->
  </footer>
</template>

<style scoped>
.cg-footer {
  width: 100%;
  max-width: 1920px;
  min-height: clamp(440px, 46vw, 800px);
  margin: 0 auto;
  background-color: #ffffff;
  background-size: cover;
  background-position: right bottom;
  background-repeat: no-repeat;
  color: #1e3928;
  overflow-x: clip;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  border-radius: 20px;
}

.cg-footer-content.container {
  width: min(1920px, calc(100% - 48px));
  max-width: none;
  margin: 0 auto;
  flex: 1 1 auto;
  display: flex;
  flex-direction: column;
  padding-top: clamp(1.5rem, 3.5vw, 3.25rem);
  padding-bottom: 0.75rem;
}

.cg-footer-content > .row {
  width: 100%;
  flex: 1 1 auto;
}

.cg-footer-main-column {
  display: flex;
  flex-direction: column;
}

.cg-footer-overlay {
  position: absolute;
  inset: 0;
  pointer-events: none;
  z-index: 0;
}

.cg-footer-logo {
  width: clamp(120px, 13vw, 220px);
  max-width: 100%;
  height: auto;
  object-fit: contain;
}

.cg-company-name {
  color: #08733c;
  font-size: clamp(1.15rem, 1.8vw, 2rem);
  font-weight: 600;
  line-height: 1.15;
}

.cg-info-list {
  gap: 0.55rem;
}

.cg-info-item {
  gap: 0.55rem;
}

.cg-info-icon {
  width: 24px;
  height: 24px;
  color: #08733c;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  font-size: 1rem;
  margin-top: 1px;
}

.cg-info-text {
  min-width: 0;
  flex: 1 1 auto;
  color: #23332a;
  text-decoration: none;
  font-size: clamp(0.72rem, 0.85vw, 0.95rem);
  font-weight: 500;
  line-height: 1.4;
  transition: color 0.2s ease;
  word-break: break-word;
}

.cg-info-text:hover {
  color: #08733c;
  text-decoration: underline;
}

.cg-phone-note {
  color: #5b6b61;
  font-weight: 400;
}

.cg-social-list {
  gap: 0.45rem;
  margin-top: 0.15rem;
  margin-bottom: 0.75rem;
}

.cg-social-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 30px;
  height: 30px;
  border-radius: 10px;
  transition: transform 0.2s ease;
}

.cg-social-btn img {
  width: 26px;
  height: 26px;
  object-fit: contain;
}

.cg-social-btn:hover {
  transform: translateY(-2px);
}

.cg-quick-links-box {
  width: 100%;
  flex: 0 0 auto;
  margin-top: auto;
  padding-top: 0.5rem;
}

.cg-quick-links-list {
  gap: 0.5rem 1.5rem;
}

.cg-nav-link {
  display: inline-block;
  color: #5a635e;
  text-decoration: none;
  font-size: 0.68rem;
  font-weight: 600;
  padding: 4px 2px;
  transition: color 0.2s ease;
}

.cg-nav-link:hover,
.cg-nav-link.router-link-active {
  color: #08733c;
}

.cg-footer-bottom {
  width: 100%;
  background: rgba(255, 255, 255, 0.94);
  backdrop-filter: blur(6px);
  border-top: 1px solid #cfe3c7;
}

.cg-bottom-text {
  color: #3f5247;
}

.cg-bottom-text strong {
  color: #05733B;
}

.cg-bottom-badge {
  color: #05733B;
  font-weight: 600;
  background: rgba(140, 197, 64, 0.16);
  border: 1px solid rgba(140, 197, 64, 0.45);
  padding: 4px 12px;
  border-radius: 999px;
}

@media (min-width: 992px) {
  .cg-footer-main-column {
    flex: 0 0 58%;
    max-width: 58%;
    justify-content: space-between;
    padding-bottom: 1rem;
  }

  .cg-footer-logo {
    width: clamp(220px, 18vw, 320px);
  }

  .cg-company-name {
    font-size: clamp(2.1rem, 2.5vw, 2.8rem);
  }

  .cg-info-list {
    gap: 0.8rem;
  }

  .cg-info-item {
    gap: 0.75rem;
  }

  .cg-info-icon {
    width: 44px;
    height: 44px;
    font-size: 1.8rem;
  }

  .cg-info-text {
    font-size: clamp(1.35rem, 1.4vw, 1.6rem);
    line-height: 1.45;
  }

  .cg-social-list {
    gap: 0.9rem;
    margin-bottom: 1.25rem;
  }

  .cg-social-btn {
    width: 58px;
    height: 58px;
  }

  .cg-social-btn img {
    width: 50px;
    height: 50px;
  }

  .cg-quick-links-list {
    gap: 0.75rem 2rem;
  }

  .cg-nav-link {
    font-size: clamp(1.15rem, 1.3vw, 1.4rem);
    padding: 12px 8px;
  }
}

@media (max-width: 991px) {
  .cg-footer {
    min-height: auto;
    background-size: cover;
    background-position: right bottom;
  }

  .cg-footer-content.container {
    width: calc(100% - 32px);
    padding-top: 1rem;
    padding-bottom: 0.5rem;
  }

  .cg-footer-main-column {
    width: min(68%, 620px);
  }

  .cg-footer-overlay {
    background: linear-gradient(90deg, rgba(255, 255, 255, 0.94) 0%, rgba(255, 255, 255, 0.82) 40%, rgba(255, 255, 255, 0.45) 52%, rgba(255, 255, 255, 0) 68%);
  }
}

@media (max-width: 575px) {
  .cg-footer-main-column {
    width: 78%;
  }

  .cg-info-text {
    font-size: 0.72rem;
  }

  .cg-quick-links-list {
    gap: 0.25rem 0.75rem;
  }
}
</style>