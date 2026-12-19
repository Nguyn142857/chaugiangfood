package com.example.chaugiangfoodbackend.module.news.dto;

import com.example.chaugiangfoodbackend.entity.News;

import java.time.LocalDateTime;

public record NewsResponse(Long id, String title, String titleEn, String titleZh, String slug,
                           String summary, String summaryEn, String summaryZh,
                           String content, String contentEn, String contentZh,
                           String imageUrl, String videoUrl,
                           String seoTitle, String seoTitleEn, String seoTitleZh,
                           String seoDescription, String seoDescriptionEn, String seoDescriptionZh, String eventType,
                           boolean featured, LocalDateTime publishedAt, Long newsCategoryId) {
    public static NewsResponse from(News news) {
        return new NewsResponse(news.getId(), news.getTitle(), news.getTitleEn(), news.getTitleZh(), news.getSlug(), news.getSummary(), news.getSummaryEn(),
                news.getSummaryZh(), news.getContent(), news.getContentEn(),
                news.getContentZh(), news.getImageUrl(), news.getVideoUrl(),
                news.getSeoTitle(), news.getSeoTitleEn(), news.getSeoTitleZh(),
                news.getSeoDescription(), news.getSeoDescriptionEn(), news.getSeoDescriptionZh(), news.getEventType(),
                Boolean.TRUE.equals(news.getFeatured()), news.getPublishedAt(), news.getNewsCategoryId());
    }
}
