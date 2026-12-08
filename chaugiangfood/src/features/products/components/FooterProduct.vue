<script setup lang="ts">
import banner from '../../../assets/social image - square/Bentre template_batcheditor_fotor (1).jpg'
</script>

<template>
  <section class="footer-product-section">
    <div class="container">
      <div class="footer-product">
        <div class="footer-product-content">
          <h1 class="partner-headline">Chau Giang Food Processing Trade</h1>
          <h2 class="company-title">A trusted partner for 100+ global brands</h2>

          <p class="company-paragraph">
            Established in 1990, Chau Giang Food Processing Trade Co Ltd., has grown into a trusted beverage
            manufacturer in Vietnam.
          </p>

          <p class="company-paragraph">
            We carefully select premium-quality ingredients and apply modern production
            processes to ensure the highest standards in every product. Our portfolio includes pure coconut water,
            coconut water with pulp, fruit-infused coconut beverages, coconut milk, and a wide range of refreshing
            drinks.
          </p>

          <p class="company-paragraph">
            With a team of experienced technicians, Chau Giang effectively handles and optimizes all production
            processes, ensuring consistent quality and efficiency. We continuously optimize costs across production,
            sales, and marketing to offer the most competitive pricing to our partners.</p>
          <p class="company-paragraph">
            Chau Giang’s products are known for their natural taste and rich nutritional value, delivering a refreshing
            and enjoyable drinking experience. In addition, we are committed to providing the best service, including
            fast shipment, flexible payment terms, and attractive incentives for bulk orders.</p>
          <p class="company-paragraph">
            Beyond the domestic market, Chau Giang Beverage has expanded globally, supplying to various countries and
            regions. We offer flexible solutions for both bulk purchasing and wholesale distribution through a strong
            international network.
          </p>

          <p class="company-paragraph">
            More than a reliable OEM &amp; ODM partner, Chau Giang Beverage is ready to support
            you in building and growing your own beverage brand.
          </p>
        </div>

        <div class="footer-product-media">
          <img :src="banner" alt="Chau Giang Food Processing Trade Banner" class="footer-product-image"
            loading="lazy" />
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.footer-product-section {
  padding: 2.5rem 0;
  color: #23332a;
}

.footer-product {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1.75rem;
}

.footer-product-content {
  width: min(100%, 1500px);
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.company-title {
  margin: 0 0 0.45rem;
  color: #08733c;
  font-size: clamp(1.35rem, 2.2vw, 1.9rem);
  font-weight: 700;
  line-height: 1.25;
  letter-spacing: 0.04em;
  text-transform: uppercase;
}

.partner-headline {
  margin: 0 0 1.15rem;
  color: #1e3928;
  font-size: clamp(1.5rem, 2.6vw, 2.2rem);
  font-weight: 700;
  line-height: 1.25;
}

.company-paragraph {
  color: #000;
  font-family: var(--font-sans);
  font-size: 1.15rem;
  font-weight: 400;
  letter-spacing: 0.03em;
  /* Tách khoảng cách giữa các ký tự theo chiều ngang */
  word-spacing: 0.12em;
  /* Tách khoảng cách giữa các từ theo chiều ngang */
  line-height: 1.9;
  /* Tách khoảng cách giữa các dòng theo chiều dọc */
}

.company-paragraph:last-child {
  margin-bottom: 0;
}

.footer-product-media {
  width: 100%;
  overflow: hidden;
  border-radius: 14px;
}

.footer-product-image {
  display: block;
  width: 100%;
  height: auto;
  object-fit: cover;
}
</style>