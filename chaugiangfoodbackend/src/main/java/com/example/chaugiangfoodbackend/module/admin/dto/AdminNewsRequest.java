package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.NewsStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record AdminNewsRequest(
        @NotBlank @Size(max = 255) String title,
        @Size(max = 255) String titleEn,
        @Size(max = 255) String titleZh,
        @NotBlank @Size(max = 255) String slug,
        String summary,
        String summaryEn,
        String summaryZh,
        @NotBlank String content,
        String contentEn,
        String contentZh,
        @Size(max = 500) String imageUrl,
        @Size(max = 500) String videoUrl,
        @Size(max = 255) String seoTitle,
        @Size(max = 255) String seoTitleEn,
        @Size(max = 255) String seoTitleZh,
        @Size(max = 500) String seoDescription,
        @Size(max = 500) String seoDescriptionEn,
        @Size(max = 500) String seoDescriptionZh,
        Long newsCategoryId,
        @NotBlank @Size(max = 20) String eventType,
        @NotNull NewsStatus status,
        boolean featured
) {}
