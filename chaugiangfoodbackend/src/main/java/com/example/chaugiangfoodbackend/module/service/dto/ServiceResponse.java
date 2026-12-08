package com.example.chaugiangfoodbackend.module.service.dto;

import com.example.chaugiangfoodbackend.entity.Service;

import java.time.LocalDateTime;

public record ServiceResponse(Long id, String title, String titleEn, String slug,
                              String shortDescription, String shortDescriptionEn,
                              String content, String contentEn, String thumbnailUrl,
                              LocalDateTime publishedAt) {
    public static ServiceResponse from(Service service) {
        return new ServiceResponse(service.getId(), service.getTitle(), service.getTitleEn(), service.getSlug(),
                service.getShortDescription(), service.getShortDescriptionEn(), service.getContent(),
                service.getContentEn(), service.getThumbnailUrl(), service.getPublishedAt());
    }
}
