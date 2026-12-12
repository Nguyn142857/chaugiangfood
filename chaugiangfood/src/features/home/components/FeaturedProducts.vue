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
      <div class="product-grid">
        <article v-for="product in featuredProducts" :key="product.id" class="product-card">
          <div class="product-image-wrap">
            <img :src="product.image" :alt="product.name" />
            <div class="product-overlay">
              <span>{{ product.category }}</span>
              <h3>{{ product.name }}</h3>
            </div>
          </div>
        </article>
      </div>
    </div>
  </section>
</template>

<style scoped>
.product-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 22px;
}

.product-card {
  overflow: hidden;
  border: 1px solid #dbe8db;
  border-radius: 20px;
  background: #ffffff;
  transition: transform 0.25s ease, box-shadow 0.25s ease;
}

.product-card:hover {
  transform: translateY(-6px);
  box-shadow: 0 18px 36px rgba(5, 115, 59, 0.12);
}

.product-image-wrap {
  position: relative;
  aspect-ratio: 1 / 1;
  overflow: hidden;
  background: #edf3e9;
}

.product-image-wrap img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.45s ease;
}

.product-card:hover .product-image-wrap img {
  transform: scale(1.06);
}

.product-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
  padding: 22px;
  color: #ffffff;
  background: linear-gradient(to top, rgba(7, 52, 30, 0.92), rgba(7, 52, 30, 0));
  opacity: 0;
  transform: translateY(12px);
  transition: opacity 0.3s ease, transform 0.3s ease;
}

.product-card:hover .product-overlay,
.product-card:focus-within .product-overlay {
  opacity: 1;
  transform: translateY(0);
}

.product-overlay span {
  color: #b7ea6c;
  font-size: 0.72rem;
  font-weight: 800;
  letter-spacing: 0.09em;
  text-transform: uppercase;
}

.product-overlay h3 {
  margin: 7px 0 0;
  color: #ffffff;
  font-size: 1.12rem;
  font-weight: 800;
  line-height: 1.35;
}

@media (max-width: 991.98px) {
  .product-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 575.98px) {
  .product-grid {
    grid-template-columns: 1fr;
  }
}
</style>