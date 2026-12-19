package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsStatus;

import java.time.LocalDateTime;

public record AdminNewsResponse(
        Long id,
        String title,
        String titleEn,
        String titleZh,
        String slug,
        String summary,
        String summaryEn,
        String summaryZh,
        String content,
        String contentEn,
        String contentZh,
        String imageUrl,
        String videoUrl,
        String seoTitle,
        String seoTitleEn,
        String seoTitleZh,
        String seoDescription,
        String seoDescriptionEn,
        String seoDescriptionZh,
        Long newsCategoryId,
        String eventType,
        NewsStatus status,
        boolean featured,
        LocalDateTime publishedAt,
        LocalDateTime createdAt
) {
    public static AdminNewsResponse from(News news) {
        return new AdminNewsResponse(news.getId(), news.getTitle(), news.getTitleEn(), news.getTitleZh(), news.getSlug(), news.getSummary(), news.getSummaryEn(),
                news.getSummaryZh(), news.getContent(), news.getContentEn(),
                news.getContentZh(), news.getImageUrl(), news.getVideoUrl(),
                news.getSeoTitle(), news.getSeoTitleEn(), news.getSeoTitleZh(),
                news.getSeoDescription(), news.getSeoDescriptionEn(), news.getSeoDescriptionZh(), news.getNewsCategoryId(), news.getEventType(), news.getStatus(),
                Boolean.TRUE.equals(news.getFeatured()), news.getPublishedAt(), news.getCreatedAt());
    }
}
