<script setup lang="ts">
import CGlogo from '../../assets/logo.png'
import FTbgimg from '../../assets/social image - square/CGF product có bệ2.png'
</script>
<style lang="css">
.FTBg {
  padding: 24px;
  width: 100%;
  max-width: 1920px;
  /* Tối đa 1920px, màn hình nhỏ tự co vừa khít */
  aspect-ratio: 1920 / 1217;
  /* Tự tính chiều cao đúng tỷ lệ ảnh 1920x1217 */
  min-height: 600px;
  /* Không bao giờ thấp hơn 600px */
  max-height: 1217px;
  /* Không bao giờ cao quá 1217px */
  margin: 0 auto;
  /* Chiều cao tối đa không vượt quá 1217px */
  background-size: cover;
  background-position: center bottom;
  background-repeat: no-repeat;
  overflow: hidden;
  /* Tránh nội dung tràn ra ngoài nếu chạm ngưỡng 1217px */
}

.nav-link {
  color: #B3B3B3;
}

.nav-link:hover {
  color: #8CC540;
}

.CGGlogo {
  width: 300px;
  max-width: 300px;
}
.phone-link {
  display: inline-block;
  font-size: 1.2em;
  font-weight: 500;
  letter-spacing: 0.2px;
  line-height: 1.2;
  transform: scaleY(1.25);
  transform-origin: top left;
}
</style>
<template>
  <footer class="container-fluid FTBg px-0 position-relative d-flex flex-column justify-content-end"
    :style="{ backgroundImage: `url('${FTbgimg}')` }">
    <!-- Logo nằm cố định ở góc trên bên trái -->

    <div class="position-absolute top-0 start-0 m-3 m-lg-4 text-start">
      <img :src="CGlogo" class="CGGlogo d-block mb-2" alt="Chau Giang Logo">
      <h1 class="mb-0" style="color: #05733B; font-size: 4em; font-weight: 300;">Chau Giang Food Processing Trade</h1>
      <div class="p-2 d-flex align-items-start gap-3" >
        <i class="bi bi-geo-alt-fill flex-shrink-0" style="font-size: 90px; line-height: 1; padding-top: 0.3em;"></i>
        <a href="https://maps.app.goo.gl/BZ3Sbkngh3mUtWuu8" target="_blank" rel="noopener noreferrer"
          class="text-decoration-none text-dark lh-sm "
          style="font-size: 2.5em; font-weight: 500; letter-spacing: 0.2px; transform: scaleY(1.25); padding-top: 0.5em;">
          Factory Block 1, Lot C1-1/X6-X7, Road D4,<br>
          Tan Phu Trung Industrial Park, Cu Chi Commune, Vietnam.
        </a>
      </div>
      <div class="p-2 d-flex align-items-start gap-3">
        <i class="bi bi-envelope-fill" style="font-size: 90px; line-height: 1;padding-top: 0.5em;"></i>
        <a href="mailto:contact@chaugiangfood.com" target="_blank" rel="noopener noreferrer"
          class="text-decoration-none text-dark lh-sm "
          style="font-size: 2.5em; font-weight: 500; letter-spacing: 0.2px; transform: scaleY(1.25); padding-top: 1.5em;">
          chaugiangfood@gmail.com
        </a>
      </div>
      <div class="p-2 d-flex align-items-start gap-3">
        <i class="bi bi-globe2" style="font-size: 90px; line-height: 1;padding-top: 0.5em;"></i>
        <a href="https://chaugiangfood.com" target="_blank" rel="noopener noreferrer"
          class="text-decoration-none text-dark lh-sm "
          style="font-size: 2.5em; font-weight: 500; letter-spacing: 0.2px; transform: scaleY(1.25); padding-top: 1.5em;">
          chaugiangfood.com
        </a>
      </div>
      <div class="p-1 d-flex align-items-start gap-3">
        <i class="bi bi-phone-fill flex-shrink-0" style="font-size: 110px; line-height: 1; padding-top: 0.7em;"></i>
        <div class="d-flex flex-column gap-2" style="padding-top: 0.1em;">
          <a href="tel:+84903722771" class="text-decoration-none text-dark phone-link" style="font-size: 2.2em; font-weight: 500; letter-spacing: 0.2px; transform: scaleY(1.25); padding-top: 1.2em;">
            +(84) 903 722 771 (Mrs. Tứ)
          </a>
          <a href="tel:+84353960786" class="text-decoration-none text-dark phone-link" style="font-size: 2.2em; font-weight: 500; letter-spacing: 0.2px; transform: scaleY(1.25); padding-top: 1.2em;">
            +(84) 353 960 786 (Mr. Gray)
          </a>
        </div>
      </div>
      <div class="p-2 d-flex align-items-start gap-3 mt-5">
        <a href="https://www.facebook.com/chaugiangfood.com.vn/"><img src="../../assets/social image - square/Facebook.png" style="width: 90px; padding-top: 1.2em"></a>
        <a href="https://www.pinterest.com/cgbeverage/"><img src="../../assets/social image - square/Pinterest.png" style="width: 90px; padding-top: 1.2em"></a>
        <!-- <a href=""><img src="../../assets/social image - square/Tiktok.png" style="width: 90px; padding-top: 1.2em"></a> -->
        <a href="https://www.youtube.com/@chaugiangbeverage"><img src="../../assets/social image - square/Youtube.png" style="width: 90px; padding-top: 1.2em"></a>
        <a href="https://www.linkedin.com/company/chau-giang-co-ltd/"><img src="../../assets/social image - square/Linkedin.png" style="width: 90px; padding-top: 1.2em"></a>
      </div>
    </div>

    <div class="container py-4" style="font-size: 1.5em; font-weight: 500; letter-spacing: 0.2px; transform: scaleY(1.25); padding-top: 1.2em;">
      <!-- Hàng menu điều hướng ngang -->
      <ul class="nav gap-3 gap-lg-2">
        <li class="nav-item">
          <a class="nav-link active text-nowrap px-1" aria-current="page" href="#">HOME</a>
        </li>
        <li class="nav-item">
          <a class="nav-link text-nowrap px-1" href="#">ABOUT US</a>
        </li>
        <li class="nav-item">
          <a class="nav-link text-nowrap px-1" href="#">PRODUCT</a>
        </li>
        <li class="nav-item">
          <a class="nav-link text-nowrap px-1" href="#">CONTACT US</a>
        </li>
      </ul>
    </div>
  </footer>
</template>