<script setup lang="js">
import bgImage from '../../../assets/social image - square/caydua.png'
import _35th from '../../../assets/social image - square/35thanni.png'
import chainuoc from '../../../assets/social image - square/chainuoc.png'
import flashcon from '../../../assets/social image - square/flashcon.png'
import star from '../../../assets/social image - square/star.png'
import freedesign from '../../../assets/social image - square/freedesign.png'
import oemodm from '../../../assets/social image - square/oemodm.png'
import credentialbook from '../../certificates/components/Certificate.vue'
</script>

<template>
    <div>
        <section class="hero-banner">
            <!-- Lớp 1: Ảnh nền biển, đồi và 2 cây dừa hai bên -->
            <img :src="bgImage" alt="Chau Giang Background" class="hero-bg" />

            <!-- Lớp 2: Nội dung chữ ở khoảng trống bầu trời phía trên -->
            <div class="hero-content">
                <h1>Chau Giang Food Processing Trade</h1>
                <p>
                    Established in 1990, Chau Giang Food Processing Trade Company,
                    with more than 35 years of experience, is currently by extending its
                    cutting-edge production line system and forstering its expansion
                    into international markets, while continuously providing the highest
                    level of customer service to meet product quality and demand.
                </p>
            </div>

            <!-- Lớp 3: Số 35th nằm đè lên mặt biển & bãi cát -->
            <div class="hero-35th">
                <img :src="_35th" alt="35th Anniversary" />
            </div>
        </section>
        <section class="content-section">
            <div class="container py-5">
                <h2 class="section-title">Why choose us ?</h2>
                <div>
                    <ul>
                        <li><img :src="chainuoc" alt="Chainuoc" />FREE SAMPLE</li>
                        <li><img :src="oemodm" alt="Oemodm" />OEM - ODM</li>
                        <li><img :src="freedesign" alt="Freedesign" />FREE LABEL DESIGN</li>
                        <li><img :src="star" alt="Star" />HIGH QUALITY</li>
                        <li><img :src="flashcon" alt="Flashcon" />FLASH DELIVERY</li>
                    </ul>
                </div>
            </div>
        </section>
        <credentialbook/>
    </div>

</template>

<style lang="css" scoped>
.hero-banner {
    position: relative;
    width: 100%;
    overflow: hidden;
}

/* 1. Ảnh nền quyết định chiều cao tự nhiên của banner */
.hero-bg {
    width: 100%;
    height: auto;
    display: block;
}

/* 2. Đoạn text nằm ở vùng bầu trời giữa 2 tán dừa */
.hero-content {
    position: absolute;
    top: 18%;
    /* Điều chỉnh lên/xuống cho khớp khoảng trắng bầu trời */
    left: 50%;
    transform: translateX(-50%);
    width: 90%;
    max-width: 650px;
    text-align: center;
    z-index: 2;
}

.hero-content h1 {
    color: #1b6b38;
    font-size: clamp(1.4rem, 2.5vw, 2.2rem);
    margin-bottom: 12px;
}

.hero-content p {
    color: #6bbf47;
    font-size: clamp(0.85rem, 1.1vw, 1rem);
    line-height: 1.5;
}

/* 3. Số 35th đè lên phần biển và bờ cát */
.hero-35th {
    position: absolute;
    bottom: 6%;
    /* Neo theo mép dưới để luôn chạm đúng bờ cát */
    left: 50%;
    transform: translateX(-50%);
    width: 34%;
    /* Tỷ lệ chiều rộng của số 35th so với toàn banner */
    max-width: 1480px;
    z-index: 3;
    pointer-events: none;
}

.hero-35th img {
    width: 100%;
    height: auto;
    display: block;
}
</style>