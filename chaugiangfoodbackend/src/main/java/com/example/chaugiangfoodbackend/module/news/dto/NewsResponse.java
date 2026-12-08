package com.example.chaugiangfoodbackend.module.news.dto;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsEventType;

import java.time.LocalDateTime;

public record NewsResponse(Long id, String title, String titleEn, String slug,
                           String summary, String summaryEn, String content, String contentEn,
                           String imageUrl, String videoUrl, NewsEventType eventType,
                           boolean featured, LocalDateTime publishedAt) {
    public static NewsResponse from(News news) {
        return new NewsResponse(news.getId(), news.getTitle(), news.getTitleEn(), news.getSlug(),
                news.getSummary(), news.getSummaryEn(), news.getContent(), news.getContentEn(),
                news.getImageUrl(), news.getVideoUrl(), news.getEventType(),
                Boolean.TRUE.equals(news.getFeatured()), news.getPublishedAt());
    }
}
