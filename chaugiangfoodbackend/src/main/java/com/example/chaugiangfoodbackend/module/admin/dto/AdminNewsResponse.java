package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsEventType;
import com.example.chaugiangfoodbackend.entity.NewsStatus;

import java.time.LocalDateTime;

public record AdminNewsResponse(
        Long id,
        String title,
        String titleEn,
        String slug,
        String summary,
        String summaryEn,
        String content,
        String contentEn,
        String imageUrl,
        String videoUrl,
        Long newsCategoryId,
        NewsEventType eventType,
        NewsStatus status,
        boolean featured,
        LocalDateTime publishedAt,
        LocalDateTime createdAt
) {
    public static AdminNewsResponse from(News news) {
        return new AdminNewsResponse(news.getId(), news.getTitle(), news.getTitleEn(), news.getSlug(),
                news.getSummary(), news.getSummaryEn(), news.getContent(), news.getContentEn(),
                news.getImageUrl(), news.getVideoUrl(), news.getNewsCategoryId(), news.getEventType(), news.getStatus(),
                Boolean.TRUE.equals(news.getFeatured()), news.getPublishedAt(), news.getCreatedAt());
    }
}
