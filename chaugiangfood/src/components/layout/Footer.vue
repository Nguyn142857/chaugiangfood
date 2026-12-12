<script setup lang="ts">
import CGlogo from '../../assets/logo.png'
import FTbgimg from '../../assets/social image - square/CGF product có bệ2.png'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()
</script>

<template>
  <footer class="cg-footer position-relative" :style="{ backgroundImage: `url('${FTbgimg}')` }">
    <!-- Lớp phủ gradient nền: sáng rõ bên trái, mờ dần sang phải để lộ ảnh sản phẩm -->
    <div class="cg-footer-overlay"></div>

    <!-- Nội dung chính dồn về bên trái, chừa trống góc phải -->
    <div class="container cg-footer-content position-relative z-1">
      <div class="row gy-4 gx-lg-5 justify-content-start align-items-stretch">
        <!-- Cột trái: Thương hiệu + Contact Information + Social Links -->
        <div class="col-12 col-lg-7 cg-footer-main-column text-start">
          <img :src="CGlogo" class="cg-footer-logo mb-3" alt="Chau Giang Food Logo" style="width: 350px;" />
          <h1 class="cg-company-name">
            Chau Giang Food Processing Trade Co., Ltd.
          </h1>
          <p class="cg-company-desc mb-4">
            {{ t('footer.description') }}
          </p>

          <!-- Contact Information -->
          <h3 class="cg-footer-heading mt-4">{{ t('footer.contact') }}</h3>
          <ul class="list-unstyled d-flex flex-column gap-3 mb-4">
            <li class="d-flex align-items-start gap-3">
              <span class="cg-info-icon">
                <i class="bi bi-geo-alt-fill cg-info-icon2"></i>
              </span>
              <a href="https://maps.app.goo.gl/BZ3Sbkngh3mUtWuu8" target="_blank" rel="noopener noreferrer"
                class="cg-info-text">
                Factory Block 1, Lot C1-1/X6-X7, Road D4, Tan Phu Trung Industrial Park, Cu Chi District, HCMC,
                VietNam
              </a>
            </li>
            <li class="d-flex align-items-start gap-3">
              <span class="cg-info-icon">
                <i class="bi bi-geo-alt-fill cg-info-icon2"></i>
              </span>
              <a href="https://maps.app.goo.gl/BZ3Sbkngh3mUtWuu8" target="_blank" rel="noopener noreferrer"
                class="cg-info-text">
                Lô A5-6, Đường D2, Khu A5, Quốc lộ 22, xã Tân Phú Trung, huyện Củ Chi, TP.HCM, VietNam
              </a>
            </li>

            <li class="d-flex align-items-start gap-3">
              <span class="cg-info-icon">
                <i class="bi bi-telephone-fill cg-info-icon2"></i>
              </span>
              <div class="d-flex flex-column gap-1">
                <a href="tel:+84903722771" class="cg-info-text">
                  +(84) 903 722 771 <span class="text-muted fw-normal">(Mrs. Tứ)</span>
                </a>
                <a href="tel:+84353960786" class="cg-info-text">
                  +(84) 353 960 786 <span class="text-muted fw-normal">(Mr. Gray)</span>
                </a>
              </div>
            </li>

            <li class="d-flex align-items-center gap-3">
              <span class="cg-info-icon">
                <i class="bi bi-envelope-fill cg-info-icon2"></i>
              </span>
              <a href="mailto:chaugiangfood@gmail.com" class="cg-info-text">
                chaugiangfood@gmail.com
              </a>
            </li>

            <li class="d-flex align-items-center gap-3">
              <span class="cg-info-icon">
                <i class="bi bi-globe2 cg-info-icon2"></i>
              </span>
              <a href="https://chaugiangfood.com" target="_blank" rel="noopener noreferrer" class="cg-info-text">
                chaugiangfood.com
              </a>
            </li>
          </ul>

          <!-- Social Links -->
          <div class="d-flex align-items-center gap-2">
            <a href="https://www.facebook.com/chaugiangfood.com.vn/" target="_blank" rel="noopener noreferrer"
              class="cg-social-btn" aria-label="Facebook">
              <img src="../../assets/social image - square/Facebook.png" alt="Facebook" />
            </a>
            <a href="https://www.pinterest.com/cgbeverage/" target="_blank" rel="noopener noreferrer"
              class="cg-social-btn" aria-label="Pinterest">
              <img src="../../assets/social image - square/Pinterest.png" alt="Pinterest" />
            </a>
            <a href="https://www.youtube.com/@chaugiangbeverage" target="_blank" rel="noopener noreferrer"
              class="cg-social-btn" aria-label="YouTube">
              <img src="../../assets/social image - square/Youtube.png" alt="YouTube" />
            </a>
            <a href="https://www.linkedin.com/company/chau-giang-co-ltd/" target="_blank" rel="noopener noreferrer"
              class="cg-social-btn" aria-label="LinkedIn">
              <img src="../../assets/social image - square/Linkedin.png" alt="LinkedIn" />
            </a>
          </div>

          <!-- Quick Links nằm riêng ở dưới -->
          <div class="cg-quick-links-box">
            <h3 class="cg-footer-heading mb-3">{{ t('footer.quickLinks') }}</h3>
            <ul class="list-unstyled d-flex flex-wrap gap-2 mb-0">
              <li><a class="cg-nav-link" href="/">{{ t('nav.home') }}</a></li>
              <li><a class="cg-nav-link" href="/about">{{ t('nav.about') }}</a></li>
              <li><a class="cg-nav-link" href="/products">{{ t('nav.products') }}</a></li>
              <li><a class="cg-nav-link" href="/certificate">{{ t('nav.certificate') }}</a></li>
              <li><a class="cg-nav-link" href="/contact">{{ t('nav.contact') }}</a></li>
            </ul>
          </div>
        </div>
      </div>
    </div>

    <!-- Bottom Copyright nằm ngoài khung trên và nằm dưới cùng -->
    <div class="cg-footer-bottom position-relative z-2 py-3">
      <div class="container d-flex flex-column flex-md-row justify-content-between align-items-center gap-2">
        <p class="mb-0 small cg-bottom-text">
          © {{ new Date().getFullYear() }} <strong>Chau Giang Food Processing Trade Co., Ltd.</strong>
          {{ t('footer.rights') }}
        </p>
        <!-- <p class="mb-0 small cg-bottom-text">
          Designed by <strong>Nguyen142857</strong>
        </p> -->
        <span class="small cg-bottom-badge">
          {{ t('footer.badge') }}
        </span>
      </div>
    </div>
  </footer>
</template>

<style scoped>
.cg-footer {
  width: 100%;
  max-width: 1920px;
  min-height: 1217px;
  margin: 0 auto;
  background-size: cover;
  background-position: center bottom;
  background-repeat: no-repeat;
  color: #1e3928;
  overflow-x: clip;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
}

.cg-footer-content.container {
  width: min(1600px, calc(100% - 48px));
  max-width: none;
  margin-left: clamp(16px, 2.5vw, 40px);
  margin-right: auto;
  flex: 1 1 auto;
  display: flex;
  padding-top: clamp(2rem, 5vw, 5.5rem);
  padding-bottom: clamp(2rem, 5vw, 5.5rem);
}

.cg-footer-content>.row {
  width: 100%;
  flex: 1 1 auto;
}

.cg-footer-main-column {
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  transform: translateX(-12px);
}

.cg-footer-overlay {
  position: absolute;
  inset: 0;
  pointer-events: none;
  z-index: 0;
}

.cg-footer-logo {
  width: 170px;
  height: auto;
  object-fit: contain;
}

.cg-company-name {
  color: #08733c;
  font-size: 1.8rem;
  font-weight: 700;
  line-height: 1.35;
}

.cg-company-desc {
  color: #000000;
  font-size: 1.25rem;
  line-height: 1.6;
  max-width: 740px;
  font-family: var(--font-sans);
  font-weight: 700;
}

.cg-footer-heading {
  padding-top: 15px;
  color: #1e3928;
  font-size: 1.15rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  margin-bottom: 1rem;
}

.cg-quick-links-box {
  padding-top: 0.25rem;
}

.cg-nav-link {
  color: #46594e;
  text-decoration: none;
  font-size: 0.92rem;
  font-weight: 600;
  padding: 15px 10px;
  border-radius: 6px;
  background-color: rgba(255, 255, 255, 0.8);
  border: 1px solid #d5e6cf;
  transition: all 0.2s ease;
  display: inline-block;
}

.cg-nav-link:hover {
  color: #ffffff;
  background-color: #08733c;
  border-color: #08733c;
}

.cg-info-icon {
  width: 54px;
  height: 54px;
  border-radius: 8px;
  background: linear-gradient(135deg, #05733B 0%, #8CC540 100%);
  border: none;
  color: #ffffff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  font-size: 0.95rem;
  box-shadow: 0 3px 8px rgba(5, 115, 59, 0.22);
}

.cg-info-text {
  color: #23332a;
  text-decoration: none;
  font-size: 1.25rem;
  font-weight: 500;
  line-height: 1.5;
  transition: color 0.2s ease;
}

.cg-info-text:hover {
  color: #08733c;
  text-decoration: underline;
}

.cg-social-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 58px;
  height: 58px;
  border-radius: 50%;
  background: #ffffff;
  border: 1px solid #d5e6cf;
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.cg-social-btn img {
  width: 40px;
  height: 40px;
  object-fit: contain;
}

.cg-social-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 10px rgba(8, 115, 60, 0.15);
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

@media (max-width: 991px) {
  .cg-footer {
    min-height: 680px;
    background-size: cover;
  }

  .cg-footer-content.container {
    width: calc(100% - 32px);
    flex: 0 0 auto;
    padding-top: 2rem;
    padding-bottom: 2rem;
  }

  .cg-footer-content>.row {
    flex: 0 0 auto;
  }

  .cg-footer-main-column {
    display: block;
    transform: none;
  }

  .cg-footer-overlay {
    background: rgba(248, 252, 246, 0.94);
  }
}
</style>