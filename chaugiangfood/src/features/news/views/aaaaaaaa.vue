<script setup lang="js">
import { ref } from 'vue'
import bgImage from '../../../assets/social image - square/Bentre template_batcheditor_fotor (1).jpg'

const tocItems = ref([
  { id: 'section-1', title: 'Dragon Ocean 2026 – Một hành trình kết nối và gắn kết' },
  { id: 'section-2', title: 'Xây dựng tinh thần đồng đội – Làm việc hết mình, vui chơi hết mình!' },
  { id: 'section-3', title: 'Tiệc Gala – Một buổi tối tràn ngập niềm vui và những khoảnh khắc khó quên' },
  { id: 'section-4', title: 'Tôn vinh sự xuất sắc – Ghi nhận thành tích và tinh thần đồng đội' },
  { id: 'section-5', title: 'Lời cảm ơn chân thành đến Hội đồng quản trị' },
  { id: 'section-6', title: 'Hẹn gặp lại trong chuyến phiêu lưu tiếp theo!' }
])

const recentPosts = ref([
  'Đóng gói & xếp container đựng đồ uống: Container 20 feet có thể chứa được bao nhiêu thùng?',
  'Ngày hội thể thao Tan Do 2026: Tôn vinh tinh thần đồng đội, sự đoàn kết và gắn bó.',
  'Tại sao nên chọn Tan Do làm đối tác pha chế đồ uống của bạn?',
  'Thị trường ngành đồ uống: Xu hướng, hiểu biết và dự đoán năm 2027'
])
</script>

<template>
  <div class="news-article-page">
    <!-- 1. Ảnh Hero Banner tràn chiều rộng -->
    <div class="hero-banner">
      <img :src="bgImage" alt="Cover bài viết" />
    </div>

    <!-- 2. Khung nội dung chính 2 cột -->
    <div class="container main-layout">
      <!-- Cột trái: Nội dung bài viết -->
      <main class="article-content">
        <div class="article-meta">
          <span class="category-badge">CSR</span>
          <span class="publish-date">Cập nhật ngày 29/10/2026</span>
        </div>

        <h1 class="article-title">
          Chuyến đi công tác của công ty Tan Do năm 2026: Cùng nhau mạnh mẽ hơn – Vượt sóng thành công
        </h1>

        <p class="lead-text">
          Hãy cùng nhìn lại những khoảnh khắc đáng nhớ trong chuyến đi của công ty Tan Do năm 2026 nhé! 💙
        </p>

        <p>
          Ba ngày hai đêm, vô vàn nụ cười và biết bao kỷ niệm đáng nhớ. Đại gia đình đã cùng nhau hội ngộ trong chuyến đi tràn ngập niềm vui, tiếng cười và những khoảnh khắc khó quên.
        </p>

        <section id="section-1" class="content-section">
          <h2>Dragon Ocean 2026 – Một hành trình kết nối và gắn kết</h2>
          <p>
            Tạm gác lại công việc thường nhật, các đồng nghiệp có cơ hội giao lưu, chia sẻ câu chuyện và xây dựng mối quan hệ bền chặt hơn trong một bầu không khí thoải mái và thân thiện.
          </p>
          <figure class="article-figure">
            <img :src="bgImage" alt="Hình minh họa hoạt động" />
          </figure>
        </section>

        <section id="section-2" class="content-section">
          <h2>Xây dựng tinh thần đồng đội – Làm việc hết mình, vui chơi hết mình!</h2>
          <p>
            Thông qua những thử thách thú vị, phương pháp giải quyết vấn đề sáng tạo và sự hỗ trợ nhiệt tình từ đồng đội, mọi người đều có cơ hội vượt ra khỏi vùng an toàn của mình.
          </p>
        </section>
      </main>

      <!-- Cột phải: Sidebar Mục lục & Bài viết gần đây -->
      <aside class="article-sidebar">
        <!-- Box Mục lục -->
        <div class="sidebar-card toc-card">
          <div class="sidebar-header">
            <h3>NỘI DUNG BÀI VIẾT</h3>
          </div>
          <ul class="toc-list">
            <li v-for="item in tocItems" :key="item.id">
              <a :href="`#${item.id}`">{{ item.title }}</a>
            </li>
          </ul>
        </div>

        <!-- Box Bài viết gần đây -->
        <div class="sidebar-card recent-card">
          <div class="sidebar-header">
            <h3>BÀI VIẾT GẦN ĐÂY</h3>
          </div>
          <ul class="recent-list">
            <li v-for="(post, idx) in recentPosts" :key="idx">
              <a href="#">{{ post }}</a>
            </li>
          </ul>
        </div>
      </aside>
    </div>
  </div>
</template>

<style scoped lang="css">
.news-article-page {
  font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
  color: #1e293b;
  background-color: #ffffff;
  line-height: 1.7;
}

/* Hero Banner */
.hero-banner {
  width: 100%;
  max-height: 440px;
  overflow: hidden;
  background-color: #f1f5f9;
}

.hero-banner img {
  width: 100%;
  height: 440px;
  object-fit: cover;
  display: block;
}

/* Container & Grid 2 cột */
.container {
  max-width: 1180px;
  margin: 0 auto;
  padding: 40px 20px 80px;
}

.main-layout {
  display: grid;
  grid-template-columns: 1fr 340px;
  gap: 48px;
  align-items: start;
}

/* Meta & Tiêu đề chính */
.article-meta {
  display: flex;
  align-items: center;
  gap: 14px;
  margin-bottom: 16px;
}

.category-badge {
  background-color: #f1f5f9;
  color: #475569;
  font-size: 12px;
  font-weight: 700;
  padding: 4px 12px;
  border-radius: 6px;
  letter-spacing: 0.04em;
}

.publish-date {
  font-size: 14px;
  color: #64748b;
}

.article-title {
  font-size: 32px;
  font-weight: 800;
  line-height: 1.3;
  color: #0f172a;
  margin: 0 0 20px;
}

.lead-text {
  font-size: 17px;
  font-weight: 500;
  color: #334155;
  margin-bottom: 16px;
}

.content-section {
  margin-top: 36px;
}

.content-section h2 {
  font-size: 22px;
  font-weight: 700;
  color: #0f172a;
  margin: 0 0 14px;
}

.article-figure {
  margin: 24px 0;
  border-radius: 12px;
  overflow: hidden;
}

.article-figure img {
  width: 100%;
  max-height: 460px;
  object-fit: cover;
  display: block;
}

/* Sidebar phải */
.article-sidebar {
  position: sticky;
  top: 24px;
  display: flex;
  flex-direction: column;
  gap: 28px;
}

.sidebar-card {
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  padding: 22px;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.03);
}

.sidebar-header h3 {
  font-size: 15px;
  font-weight: 800;
  color: #0f172a;
  letter-spacing: 0.03em;
  margin: 0 0 16px;
  padding-bottom: 12px;
  border-bottom: 1px solid #e2e8f0;
}

.toc-list,
.recent-list {
  list-style: none;
  padding: 0;
  margin: 0;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.toc-list a,
.recent-list a {
  font-size: 14px;
  line-height: 1.5;
  color: #475569;
  text-decoration: none;
  display: block;
  transition: color 0.2s ease;
}

.toc-list a:hover,
.recent-list a:hover {
  color: #0284c7;
}

/* Responsive trên Mobile & Tablet */
@media (max-width: 960px) {
  .main-layout {
    grid-template-columns: 1fr;
    gap: 32px;
  }

  .article-sidebar {
    position: static;
  }

  .article-title {
    font-size: 26px;
  }
}
</style>