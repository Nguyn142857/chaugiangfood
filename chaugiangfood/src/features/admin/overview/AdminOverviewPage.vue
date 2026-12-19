<script setup lang="ts">
import type { Applicant, Article, Contact, Product, Recruitment, Report } from '../shared/types'
import { newsContentTypeName } from '../../news/newsContentTypes'

defineProps<{
  report: Report | null
  loading: boolean
  maxMonthlyActivity: number
  applicants: Applicant[]
  contacts: Contact[]
  articles: Article[]
  recruitments: Recruitment[]
  products: Product[]
}>()

defineEmits<{
  refresh: []
  navigate: [section: 'products' | 'news' | 'recruitments' | 'applications' | 'contacts']
}>()

function initials(name: string) {
  return name.split(/\s+/).filter(Boolean).slice(0, 2).map((part) => part[0]).join('').toUpperCase()
}

function formatDate(value: string) {
  if (!value) return ''
  return new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' }).format(new Date(value))
}

function applicationStatus(status: Applicant['status']) {
  const labels: Record<Applicant['status'], string> = {
    NEW: 'Mới',
    REVIEWING: 'Đang xem',
    INTERVIEW: 'Phỏng vấn',
    ACCEPTED: 'Đạt',
    REJECTED: 'Từ chối',
    WITHDRAWN: 'Rút'
  }
  return labels[status]
}

function contactStatus(status: Contact['status']) {
  const labels: Record<Contact['status'], string> = {
    UNANSWERED: 'Chưa trả lời',
    PROCESSING: 'Đang xử lý',
    ANSWERED: 'Đã phản hồi',
    CLOSED: 'Đã đóng'
  }
  return labels[status]
}

function productStatus(status: Product['status']) {
  const labels: Record<Product['status'], string> = {
    DRAFT: 'Bản nháp',
    ACTIVE: 'Đang bán',
    INACTIVE: 'Tạm ẩn',
    OUT_OF_STOCK: 'Hết hàng'
  }
  return labels[status]
}
</script>

<template>
  <section class="section-content admin-overview-page">
    <div v-if="loading" class="loading-state">Đang tải báo cáo...</div>
    <template v-else-if="report">
      <div class="stat-grid">
        <article class="stat-card">
          <span class="stat-icon green">SP</span>
          <div>
            <p>Tổng sản phẩm</p><strong>{{ report.products }}</strong><small>{{ report.activeProducts }} đang
              bán</small>
          </div>
        </article>
        <article class="stat-card">
          <span class="stat-icon blue">BV</span>
          <div>
            <p>Bài viết đã đăng</p><strong>{{ report.publishedArticles }}</strong><small>Tin tức và sự kiện</small>
          </div>
        </article>
        <article class="stat-card">
          <span class="stat-icon amber">TD</span>
          <div>
            <p>Vị trí đang tuyển</p><strong>{{ report.openPositions }}</strong><small>Đang nhận hồ sơ</small>
          </div>
        </article>
        <article class="stat-card">
          <span class="stat-icon violet">HS</span>
          <div>
            <p>Hồ sơ mới</p><strong>{{ report.newApplications }}</strong><small>{{ report.applicationsLast30Days }}
              trong 30 ngày</small>
          </div>
        </article>
        <article class="stat-card">
          <span class="stat-icon coral">KH</span>
          <div>
            <p>Liên hệ chưa trả lời</p><strong>{{ report.unansweredContacts }}</strong><small>{{
              report.contactsLast30Days }} trong 30 ngày</small>
          </div>
        </article>
      </div>
      <section class="dashboard-panel quick-actions flash-panel">
        <div class="panel-heading">
          <div>
            <h2>Tác vụ nhanh</h2>
            <p>Thao tác thường dùng</p>
          </div>
        </div>
        <div class="action-grid">
          <button type="button" @click="$emit('navigate', 'products')"><span
              class="action-icon green">＋</span><span><strong>Thêm sản phẩm</strong><small>Đăng tải sản phẩm
                mới</small></span></button>
          <button type="button" @click="$emit('navigate', 'news')"><span
              class="action-icon blue">＋</span><span><strong>Tạo bài viết</strong><small>Đăng tin tức hoặc sự
                kiện</small></span></button>
          <button type="button" @click="$emit('navigate', 'recruitments')"><span
              class="action-icon amber">＋</span><span><strong>Tạo tuyển dụng</strong><small>Mở vị trí
                mới</small></span></button>
          <button type="button" @click="$emit('navigate', 'contacts')"><span
              class="action-icon coral">◷</span><span><strong>Xử lý liên hệ</strong><small>Phản hồi khách
                hàng</small></span></button>
        </div>
      </section>
      <div class="report-panel">
        <div class="panel-heading">
          <div>
            <h2>Hoạt động 6 tháng</h2>
            <p>Số hồ sơ ứng tuyển và liên hệ khách hàng mới theo tháng</p>
          </div>
          <button type="button" class="secondary-button" @click="$emit('refresh')">Làm mới</button>
        </div>
        <div class="chart">
          <div v-for="item in report.monthlyActivity" :key="item.month" class="chart-column">
            <div class="bar-stack">
              <span class="bar applications"
                :style="{ height: `${Math.max(3, item.applications / maxMonthlyActivity * 150)}px` }"
                :title="`${item.applications} hồ sơ`"></span>
              <span class="bar contacts"
                :style="{ height: `${Math.max(3, item.contacts / maxMonthlyActivity * 150)}px` }"
                :title="`${item.contacts} liên hệ`"></span>
            </div>
            <small>{{ item.month }}</small>
          </div>
        </div>
        <div class="chart-legend"><span><i class="legend-dot green-bg"></i> Hồ sơ ứng tuyển</span><span><i
              class="legend-dot blue-bg"></i> Liên hệ</span></div>
      </div>
      <div class="dashboard-grid">
        <section class="dashboard-panel recent-applications">
          <div class="panel-heading">
            <div>
              <h2>Hồ sơ gần đây</h2>
              <p>Ứng viên mới và đang xử lý</p>
            </div>
            <button type="button" class="text-button" @click="$emit('navigate', 'applications')">Xem tất cả →</button>
          </div>
          <div v-if="applicants.length" class="recent-list">
            <article v-for="item in applicants" :key="item.id" class="recent-row">
              <span class="person-avatar violet-bg">{{ initials(item.fullName) }}</span>
              <div class="recent-row-copy">
                <strong>{{ item.fullName }}</strong>
                <small>{{ item.email }}</small>
              </div>
              <div class="recent-meta">
                <span :class="['status-pill', item.status.toLowerCase()]">{{ applicationStatus(item.status) }}</span>
                <small>{{ formatDate(item.appliedAt) }}</small>
              </div>
            </article>
          </div>
          <div v-else class="mini-empty">Chưa có hồ sơ ứng tuyển.</div>
        </section>

        <section class="dashboard-panel unanswered-contacts">
          <div class="panel-heading">
            <div>
              <h2>Liên hệ cần xử lý</h2>
              <p>Yêu cầu khách hàng mới nhất</p>
            </div>
            <button type="button" class="text-button" @click="$emit('navigate', 'contacts')">Xem tất cả →</button>
          </div>
          <div v-if="contacts.length" class="recent-list">
            <article v-for="item in contacts" :key="item.id" class="recent-row">
              <span class="person-avatar coral-bg">{{ initials(item.fullName) }}</span>
              <div class="recent-row-copy">
                <strong>{{ item.fullName }}</strong>
                <small>{{ item.supportInfo }}</small>
              </div>
              <div class="recent-meta">
                <span :class="['status-pill', item.status.toLowerCase()]">{{ contactStatus(item.status) }}</span>
                <small>{{ formatDate(item.sentAt) }}</small>
              </div>
            </article>
          </div>
          <div v-else class="mini-empty">Không có liên hệ mới.</div>
        </section>



        <section class="dashboard-panel content-overview">
          <div class="panel-heading">
            <div>
              <h2>Nội dung mới</h2>
              <p>Bài viết gần đây và trạng thái xuất bản</p>
            </div>
            <button type="button" class="text-button" @click="$emit('navigate', 'news')">Quản lý →</button>
          </div>
          <div v-if="articles.length" class="content-list">
            <article v-for="item in articles" :key="item.id">
              <div class="content-thumb"
                :style="item.imageUrl ? { backgroundImage: `url(${item.imageUrl})` } : undefined">
                <span v-if="!item.imageUrl">CG</span>
              </div>
              <div>
                <strong>{{ item.title }}</strong>
                <small>{{ newsContentTypeName(item.eventType, 'vi') }} · {{ item.featured ? 'Nổi bật' :
                  'Thường' }}</small>
              </div>
              <span :class="['status-pill', item.status.toLowerCase()]">{{ item.status === 'PUBLISHED' ? 'Đã đăng' :
                item.status === 'DRAFT' ? 'Bản nháp' : 'Lưu trữ' }}</span>
            </article>
          </div>
          <div v-else class="mini-empty">Chưa có bài viết.</div>
        </section>

        <section class="dashboard-panel product-overview">
          <div class="panel-heading">
            <div>
              <h2>Sản phẩm mới</h2>
              <p>Danh mục sản phẩm được cập nhật gần đây</p>
            </div>
            <button type="button" class="text-button" @click="$emit('navigate', 'products')">Quản lý →</button>
          </div>
          <div v-if="products.length" class="product-list">
            <article v-for="item in products" :key="item.id">
              <div class="product-thumb"
                :style="item.thumbnailUrl ? { backgroundImage: `url(${item.thumbnailUrl})` } : undefined">
                <span v-if="!item.thumbnailUrl">CG</span>
              </div>
              <div>
                <strong>{{ item.name }}</strong>
                <small>{{ item.sku }} · {{ item.volume || 'Chưa cập nhật quy cách' }}</small>
              </div>
              <span :class="['status-pill', item.status.toLowerCase()]">{{ productStatus(item.status) }}</span>
            </article>
          </div>
          <div v-else class="mini-empty">Chưa có sản phẩm.</div>
        </section>

        <section class="dashboard-panel recruitment-overview">
          <div class="panel-heading">
            <div>
              <h2>Vị trí tuyển dụng</h2>
              <p>Tình trạng các vị trí đang quản lý</p>
            </div>
            <button type="button" class="text-button" @click="$emit('navigate', 'recruitments')">Quản lý →</button>
          </div>
          <div v-if="recruitments.length" class="recruitment-list">
            <article v-for="item in recruitments" :key="item.id">
              <span class="position-mark">{{ item.positionCode.slice(0, 2) }}</span>
              <div><strong>{{ item.positionName }}</strong><small>{{ item.location || 'Chưa cập nhật địa điểm' }} · {{
                  item.quantity }} vị trí</small></div>
              <span :class="['status-pill', item.status.toLowerCase()]">{{ item.status === 'OPEN' ? 'Đang mở' :
                item.status === 'CLOSED' ? 'Đã đóng' : 'Bản nháp' }}</span>
            </article>
          </div>
          <div v-else class="mini-empty">Chưa có vị trí tuyển dụng.</div>
        </section>
      </div>
    </template>
  </section>
</template>

<style scoped>
.stat-grid {
  margin-bottom: 28px;
}

.flash-panel {
  margin: 0 0 18px;
  border-top: 1px solid #edf1ec;
  box-shadow: 0 8px 24px rgba(34, 66, 43, .035);
}

.dashboard-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 18px;
  margin-top: 18px;
}

.dashboard-panel {
  border: 1px solid #e4eae3;
  border-radius: 18px;
  background: rgba(255, 255, 255, .94);
  box-shadow: 0 10px 30px rgba(34, 66, 43, .045);
  padding: 22px;
}

.quick-actions,
.recruitment-overview {
  grid-column: 1 / -1;
}

.panel-heading {
  align-items: center;
}

.text-button {
  border: 0;
  background: transparent;
  color: #08733c;
  font: inherit;
  font-size: 11px;
  font-weight: 800;
  cursor: pointer;
}

.recent-list,
.content-list,
.recruitment-list {
  display: grid;
  margin-top: 16px;
}

.recent-row,
.recruitment-list article {
  display: grid;
  grid-template-columns: 42px minmax(0, 1fr) auto;
  align-items: center;
  gap: 11px;
  min-height: 68px;
  border-bottom: 1px solid #edf1ec;
}

.recent-row:last-child,
.recruitment-list article:last-child {
  border-bottom: 0;
}

.person-avatar,
.position-mark {
  display: grid;
  width: 40px;
  height: 40px;
  place-items: center;
  border-radius: 12px;
  font-size: 11px;
  font-weight: 850;
}

.violet-bg {
  background: #f0eafd;
  color: #6e50a9;
}

.coral-bg {
  background: #fde9e5;
  color: #b65142;
}

.recent-row-copy,
.recruitment-list article>div,
.content-list article>div:nth-child(2) {
  min-width: 0;
}

.recent-row-copy strong,
.recent-row-copy small,
.recruitment-list strong,
.recruitment-list small,
.content-list strong,
.content-list small {
  display: block;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.recent-row-copy strong,
.recruitment-list strong,
.content-list strong {
  color: #294136;
  font-size: 12px;
}

.recent-row-copy small,
.recruitment-list small,
.content-list small,
.recent-meta small {
  margin-top: 4px;
  color: #91a097;
  font-size: 9px;
}

.recent-meta {
  display: grid;
  justify-items: end;
  gap: 4px;
}

.action-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
  margin-top: 16px;
}

.action-grid button {
  display: flex;
  align-items: center;
  gap: 11px;
  min-height: 74px;
  padding: 12px;
  border: 1px solid #e5ebe4;
  border-radius: 14px;
  background: #fff;
  color: #31483a;
  text-align: left;
  cursor: pointer;
  transition: .18s ease;
}

.action-grid button:hover {
  border-color: #bcd2c1;
  transform: translateY(-2px);
  box-shadow: 0 9px 22px rgba(34, 66, 43, .07);
}

.action-grid button>span:last-child {
  min-width: 0;
}

.action-grid strong,
.action-grid small {
  display: block;
}

.action-grid strong {
  font-size: 11px;
}

.action-grid small {
  margin-top: 4px;
  color: #91a097;
  font-size: 9px;
}

.action-icon {
  display: grid;
  flex: 0 0 38px;
  width: 38px;
  height: 38px;
  place-items: center;
  border-radius: 11px;
  font-size: 17px;
  font-weight: 800;
}

.action-icon.green {
  background: #e4f4e8;
  color: #16763d;
}

.action-icon.blue {
  background: #e6f0fb;
  color: #356eae;
}

.action-icon.amber {
  background: #fff2dd;
  color: #a56a11;
}

.action-icon.coral {
  background: #fde9e5;
  color: #b65142;
}

.content-list article {
  display: grid;
  grid-template-columns: 52px minmax(0, 1fr) auto;
  align-items: center;
  gap: 11px;
  min-height: 72px;
  border-bottom: 1px solid #edf1ec;
}

.content-list article:last-child {
  border-bottom: 0;
}

.content-thumb {
  display: grid;
  width: 52px;
  height: 46px;
  place-items: center;
  border-radius: 10px;
  background: #edf4ed center / cover no-repeat;
  color: #08733c;
  font-size: 10px;
  font-weight: 850;
}

.recruitment-list {
  grid-template-columns: repeat(2, minmax(0, 1fr));
  column-gap: 22px;
}

.product-list {
  display: grid;
  margin-top: 16px;
}

.product-list article {
  display: grid;
  grid-template-columns: 52px minmax(0, 1fr) auto;
  align-items: center;
  gap: 11px;
  min-height: 72px;
  border-bottom: 1px solid #edf1ec;
}

.product-list article:last-child {
  border-bottom: 0;
}

.product-thumb {
  display: grid;
  width: 52px;
  height: 46px;
  place-items: center;
  border: 1px solid #edf1ec;
  border-radius: 10px;
  background: #edf4ed center / cover no-repeat;
  color: #08733c;
  font-size: 10px;
  font-weight: 850;
}

.product-list strong,
.product-list small {
  display: block;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.product-list strong {
  color: #294136;
  font-size: 12px;
}

.product-list small {
  margin-top: 4px;
  color: #91a097;
  font-size: 9px;
}

.position-mark {
  background: #eef4ef;
  color: #08733c;
}

.mini-empty {
  display: grid;
  min-height: 130px;
  place-items: center;
  color: #94a098;
  font-size: 11px;
}

@media (max-width: 1100px) {
  .action-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .recruitment-list {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 800px) {
  .dashboard-grid {
    grid-template-columns: 1fr;
  }

  .quick-actions,
  .recruitment-overview {
    grid-column: auto;
  }
}

@media (max-width: 520px) {
  .dashboard-panel {
    padding: 16px;
  }

  .action-grid {
    grid-template-columns: 1fr;
  }

  .recent-row,
  .recruitment-list article {
    grid-template-columns: 38px minmax(0, 1fr);
  }

  .recent-meta,
  .recruitment-list article>.status-pill {
    grid-column: 2;
    justify-self: start;
  }

  .content-list article {
    grid-template-columns: 46px minmax(0, 1fr);
  }

  .content-list article>.status-pill {
    grid-column: 2;
    justify-self: start;
  }
}
</style>
