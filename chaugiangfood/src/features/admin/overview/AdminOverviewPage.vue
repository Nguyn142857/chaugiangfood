<script setup lang="ts">
import type { Report } from '../shared/types'

defineProps<{
  report: Report | null
  loading: boolean
  maxMonthlyActivity: number
}>()

defineEmits<{ refresh: [] }>()
</script>

<template>
  <section class="section-content admin-overview-page">
    <div v-if="loading" class="loading-state">Đang tải báo cáo...</div>
    <template v-else-if="report">
      <div class="stat-grid">
        <article class="stat-card">
          <span class="stat-icon green">SP</span>
          <div><p>Tổng sản phẩm</p><strong>{{ report.products }}</strong><small>{{ report.activeProducts }} đang bán</small></div>
        </article>
        <article class="stat-card">
          <span class="stat-icon blue">BV</span>
          <div><p>Bài viết đã đăng</p><strong>{{ report.publishedArticles }}</strong><small>Tin tức và sự kiện</small></div>
        </article>
        <article class="stat-card">
          <span class="stat-icon amber">TD</span>
          <div><p>Vị trí đang tuyển</p><strong>{{ report.openPositions }}</strong><small>Đang nhận hồ sơ</small></div>
        </article>
        <article class="stat-card">
          <span class="stat-icon violet">HS</span>
          <div><p>Hồ sơ mới</p><strong>{{ report.newApplications }}</strong><small>{{ report.applicationsLast30Days }} trong 30 ngày</small></div>
        </article>
        <article class="stat-card">
          <span class="stat-icon coral">KH</span>
          <div><p>Liên hệ chưa trả lời</p><strong>{{ report.unansweredContacts }}</strong><small>{{ report.contactsLast30Days }} trong 30 ngày</small></div>
        </article>
      </div>
      <div class="report-panel">
        <div class="panel-heading">
          <div><h2>Hoạt động 6 tháng</h2><p>Số hồ sơ ứng tuyển và liên hệ khách hàng mới theo tháng</p></div>
          <button type="button" class="secondary-button" @click="$emit('refresh')">Làm mới</button>
        </div>
        <div class="chart">
          <div v-for="item in report.monthlyActivity" :key="item.month" class="chart-column">
            <div class="bar-stack">
              <span class="bar applications" :style="{ height: `${Math.max(3, item.applications / maxMonthlyActivity * 150)}px` }" :title="`${item.applications} hồ sơ`"></span>
              <span class="bar contacts" :style="{ height: `${Math.max(3, item.contacts / maxMonthlyActivity * 150)}px` }" :title="`${item.contacts} liên hệ`"></span>
            </div>
            <small>{{ item.month }}</small>
          </div>
        </div>
        <div class="chart-legend"><span><i class="legend-dot green-bg"></i> Hồ sơ ứng tuyển</span><span><i class="legend-dot blue-bg"></i> Liên hệ</span></div>
      </div>
    </template>
  </section>
</template>
