package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.NewsEventType;
import com.example.chaugiangfoodbackend.entity.NewsStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record AdminNewsRequest(
        @NotBlank @Size(max = 255) String title,
        @Size(max = 255) String titleEn,
        @NotBlank @Size(max = 255) String slug,
        String summary,
        String summaryEn,
        @NotBlank String content,
        String contentEn,
        @Size(max = 500) String imageUrl,
        @Size(max = 500) String videoUrl,
        Long newsCategoryId,
        @NotNull NewsEventType eventType,
        @NotNull NewsStatus status,
        boolean featured
) {}
