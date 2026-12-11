<script setup lang="ts">
import ImgCol1Rows1 from '../../../assets/1.jpg'
import ImgCol2Rows1 from '../../../assets/2.jpg'
import ImgCol3Rows1 from '../../../assets/3.jpg'
import ImgCol4Rows1 from '../../../assets/4.jpg'
import ImgCol1Rows2 from '../../../assets/5.png'
import ImgCol2Rows2 from '../../../assets/6.jpg'
import ImgCol3Rows2 from '../../../assets/7.jpg'
import ImgCol4Rows2 from '../../../assets/9.jpg'

interface ProductItem {
  id: number
  name: string
  category: string
  badge?: string
  image: string
}

const featuredProducts: ProductItem[] = [
  { id: 1, name: 'Pure Coconut Juice 330ml', category: 'Coconut Juice', badge: 'Best Seller', image: ImgCol1Rows1 },
  { id: 2, name: 'Mango Nectar Juice', category: 'Fruit Juice', badge: 'New', image: ImgCol2Rows1 },
  { id: 3, name: 'Aloe Vera Original Drink', category: 'Aloe Vera Drink', badge: 'Featured', image: ImgCol3Rows1 },
  { id: 4, name: 'Passion Fruit Sparkling', category: 'Sparkling Juice', image: ImgCol4Rows1 },
  { id: 5, name: 'Roasted Coconut Milk Drink', category: 'Milk Drink', badge: 'Special', image: ImgCol1Rows2 },
  { id: 6, name: 'Vietnamese Iced Milk Coffee', category: 'Coffee Drink', image: ImgCol2Rows2 },
  { id: 7, name: 'Pineapple Tropical Juice', category: 'Fruit Juice', image: ImgCol3Rows2 },
  { id: 8, name: 'Lychee Aloe Vera Drink', category: 'Aloe Vera Drink', badge: 'New', image: ImgCol4Rows2 },
  { id: 9, name: 'Lychee Aloe Vera Drink', category: "Bird's Nest Drink", badge: 'New', image: ImgCol4Rows2 },
  { id: 10, name: 'Lychee Aloe Vera Drink', category: 'Kombucha Drink', badge: 'New', image: ImgCol4Rows2 },
  { id: 11, name: 'Lychee Aloe Vera Drink', category: 'Basil Seed Drink', badge: 'New', image: ImgCol4Rows2 },
  { id: 12, name: 'Lychee Aloe Vera Drink', category: 'Energy Drink', badge: 'New', image: ImgCol4Rows2 }
]
</script>

<template>
  <section id="featured-products" class="py-4">
    <div class="container">
      <div class="row row-cols-2 row-cols-lg-4 g-3 g-md-4">
        <div v-for="product in featuredProducts" :key="product.id" class="col">
          <div class="cg-product-card h-100 text-start">
            <div class="cg-product-thumb position-relative">
              <img
                :src="product.image"
                class="w-100 h-100 object-fit-cover"
                :alt="product.name"
              />
              <span v-if="product.badge" class="cg-product-badge">{{ product.badge }}</span>

              <!-- Lớp chữ hiện lên khi hover -->
              <div class="cg-product-overlay d-flex flex-column justify-content-end p-3">
                <span class="cg-overlay-cat text-uppercase">{{ product.category }}</span>
                <h3 class="cg-overlay-title mb-0">{{ product.name }}</h3>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.cg-product-card {
  background: #ffffff;
  overflow: hidden;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.cg-product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 10px 22px rgba(5, 115, 59, 0.14);
}

.cg-product-thumb {
  aspect-ratio: 1 / 1;
  background: #f3f7f2;
  overflow: hidden;
}

.cg-product-thumb img {
  transition: transform 0.45s ease;
}

.cg-product-card:hover .cg-product-thumb img {
  transform: scale(1.06);
}

.cg-product-badge {
  position: absolute;
  top: 10px;
  left: 10px;
  z-index: 2;
  background: #8cc540;
  color: #193322;
  font-size: 0.72rem;
  font-weight: 700;
  padding: 4px 10px;
}

/* Lớp phủ chữ trượt từ dưới lên */
.cg-product-overlay {
  position: absolute;
  inset: 0;
  background: linear-gradient(
    to top,
    rgba(0, 0, 0, 0.92) 0%,
    rgba(5, 115, 59, 0) 100%
  );
  opacity: 0;
  transform: translateY(16px);
  transition: opacity 0.3s ease, transform 0.3s ease;
}

.cg-product-card:hover .cg-product-overlay {
  opacity: 1;
  transform: translateY(0);
}

.cg-overlay-cat {
  color: #d9f3b4;
  font-size: 0.72rem;
  font-weight: 700;
  letter-spacing: 0.08em;
  margin-bottom: 4px;
}

.cg-overlay-title {
  color: #ffffff;
  font-size: 1rem;
  font-weight: 700;
  line-height: 1.35;
}
</style>