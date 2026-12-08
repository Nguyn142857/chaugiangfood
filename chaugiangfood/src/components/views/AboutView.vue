<script setup lang="js">
import bgImage from '../../assets/social image - square/caydua.png'
import _35th from '../../assets/social image - square/35thanni.png'
</script>

<template>
    <div class="container px-0">
        <!-- Khung bọc ngoài tự co giãn theo đúng tỷ lệ thật của bgImage -->
        <div class="BGfrom position-relative w-100 overflow-hidden">

            <!-- 1. Ảnh nền bgImage hiện trọn vẹn 100% không bị cắt -->
            <img :src="bgImage" alt="Chau Giang Food" class="w-100 h-auto d-block" />
            <!-- 3. Khung chứa chữ nằm đè lên trên -->
            <div class="text-wrapper d-flex justify-content-center align-items-center p-3">
                <div class="text-box text-center">
                    <h1 class="CGFprocessingtrade">Chau Giang Food Processing Trade</h1>
                    <p class="CGFprocessingtrade2 mb-0">
                        We are a leading food processing and trading company, dedicated to delivering high-quality
                        products and exceptional service to our customers worldwide.
                    </p>
                </div>
            </div>

        </div>
    </div>
</template>

<style lang="css" scoped>
/* Ảnh _35th nằm đè lên nền */
.overlay-35th {
    position: absolute;
    top: 4%;
    right: 4%;
    width: 18%;
    /* Co giãn theo khung hình, giữ đúng tỷ lệ trên mobile & desktop */
    max-width: 160px;
    height: auto;
    z-index: 1;
}

/* Lớp phủ căn vị trí cho khung chữ */
.text-wrapper {
    position: absolute;
    inset: 0;
    /* Phủ toàn bộ khung ảnh để căn giữa dễ dàng */
    z-index: 2;
}

/* Khung chứa chữ */
.text-box {
    max-width: 680px;
    padding: 24px 32px;
    background: rgba(0, 0, 0, 0.55);
    /* Nền tối bán trong suốt (đổi thành rgba(255,255,255,0.85) nếu muốn khung sáng) */
    backdrop-filter: blur(6px);
    /* Hiệu ứng làm mờ nền phía sau khung chữ */
    border-radius: 12px;
    border: 1px solid rgba(255, 255, 255, 0.25);
    color: #ffffff;
}

.CGFprocessingtrade {
    font-size: clamp(1.25rem, 2.5vw, 2.2rem);
    /* Tự thu nhỏ chữ khi xem trên điện thoại */
    font-weight: 700;
    margin-bottom: 12px;
}

.CGFprocessingtrade2 {
    font-size: clamp(0.875rem, 1.3vw, 1.05rem);
    line-height: 1.5;
}
</style>