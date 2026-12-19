package com.example.chaugiangfoodbackend.module.service.dto;

import com.example.chaugiangfoodbackend.entity.Service;

import java.time.LocalDateTime;

public record ServiceResponse(Long id, String title, String titleEn, String titleZh, String slug,
                              String shortDescription, String shortDescriptionEn,
                              String shortDescriptionZh,
                              String content, String contentEn, String contentZh, String thumbnailUrl,
                              LocalDateTime publishedAt) {
    public static ServiceResponse from(Service service) {
        return new ServiceResponse(service.getId(), service.getTitle(), service.getTitleEn(), service.getTitleZh(), service.getSlug(), service.getShortDescription(),
                service.getShortDescriptionEn(), service.getShortDescriptionZh(),
                service.getContent(), service.getContentEn(), service.getContentZh(),
                service.getThumbnailUrl(), service.getPublishedAt());
    }
}
