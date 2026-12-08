<script setup lang="ts">
import CGlogo from '../../assets/logo.png'
</script>

<style scoped>
.custom-navbar {
  min-height: 96px;
}

@media (min-width: 992px) {
  .custom-navbar {
    min-height: 115px;
  }

  .custom-navbar .nav-item:not(.logo-item) {
    flex: 1 1 0;
  }
}

.custom-navbar .nav-link:hover {
  color: #8cc540;
}
.custom-navbar .nav-link {
  font-size: 16px;
  font-weight: 600;
  letter-spacing: 0.5px;
  color: rgba(0, 0, 0, 0.6); /* Màu nhạt hơn khi chưa chọn */
  transition: color 0.2s ease;
}
.custom-navbar .nav-link.active,
.custom-navbar .nav-link.router-link-exact-active {
  color: #05733B !important; /* Đổi sang #5a8f1d hoặc #8cc540 nếu muốn đậm theo màu xanh chủ đạo */
  font-weight: 800;
}
@media (min-width: 1200px) {
  .custom-navbar .nav-link {
    font-size: 1.5em;   
    color: #000;  /* Cỡ chữ trên màn hình lớn */
    font-weight: 700;
    /* 100: siêu mỏng, 300: mỏng nhẹ, 400: bình thường, 700: đậm */
    letter-spacing: 0.5px;
  }
}
</style>

<template>
  <nav class="navbar navbar-expand-lg py-3 custom-navbar">
    <div class="container">
      <!-- Logo hiển thị trên Mobile (ẩn trên Desktop) -->
      <router-link class="navbar-brand d-lg-none" to="/">
        <img :src="CGlogo" width="80" alt="Chau Giang Food Logo">
      </router-link>

      <!-- Nút Hamburger trên Mobile -->
      <button
        class="navbar-toggler ms-auto"
        type="button"
        data-bs-toggle="collapse"
        data-bs-target="#navbarSupportedContent"
        aria-controls="navbarSupportedContent"
        aria-expanded="false"
        aria-label="Toggle navigation"
      >
        <span class="navbar-toggler-icon"></span>
      </button>

      <!-- Danh sách menu -->
      <div class="collapse navbar-collapse" id="navbarSupportedContent">
        <ul class="navbar-nav w-100 align-items-center text-center gap-2 gap-lg-0">
          <li class="nav-item">
            <router-link class="nav-link  text-nowrap py-2" active-class="active" to="/">
              HOME
            </router-link>
          </li>
          <li class="nav-item">
            <router-link class="nav-link  text-nowrap py-2" active-class="active" to="/about">
              ABOUT US
            </router-link>
          </li>
          <li class="nav-item">
            <ul>
              <li></li>
              <li></li>
              <li></li>
              <li></li>
            </ul>
            <router-link class="nav-link  text-nowrap py-2" active-class="active" to="/products">
              PRODUCT
            </router-link>
          </li>

          <!-- Logo nằm giữa trên Desktop (ẩn trên Mobile) -->
          <li class="nav-item logo-item d-none d-lg-block px-lg-4">
            <router-link class="navbar-brand m-0 p-0" to="/">
              <img :src="CGlogo" height="100px"  alt="Chau Giang Food Logo">
            </router-link>
          </li>

          <li class="nav-item">
            <router-link class="nav-link  text-nowrap py-2" active-class="active" to="/certificate">
              CERTIFICATE
            </router-link>
          </li>
          <li class="nav-item">
            <router-link class="nav-link  text-nowrap py-2" active-class="active" to="/news">
              NEWS
            </router-link>
          </li>
          <li class="nav-item">
            <router-link class="nav-link  text-nowrap py-2" active-class="active" to="/contact">
              CONTACT US
            </router-link>
          </li>
          <li class="nav-item">
            <router-link class="nav-link  text-nowrap py-2" active-class="active" to="/recruitment">
              RECRUITMENT 
            </router-link>
          </li>
        </ul>
      </div>
    </div>
  </nav>
</template>