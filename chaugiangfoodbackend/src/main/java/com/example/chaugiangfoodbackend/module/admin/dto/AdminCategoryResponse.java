package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.NewsCategory;

import java.time.LocalDateTime;

public record AdminCategoryResponse(
        Long id,
        String name,
        String nameEn,
        String nameZh,
        String slug,
        String description,
        String descriptionEn,
        String descriptionZh,
        String imageUrl,
        Integer sortOrder,
        Boolean active,
        LocalDateTime createdAt,
        LocalDateTime updatedAt
) {
    public static AdminCategoryResponse from(Category category) {
        return new AdminCategoryResponse(
                category.getId(), category.getName(), category.getNameEn(), category.getNameZh(), category.getSlug(), category.getDescription(),
                category.getDescriptionEn(), category.getDescriptionZh(), category.getImageUrl(),
                category.getSortOrder(), category.getActive(), category.getCreatedAt(), category.getUpdatedAt()
        );
    }

    public static AdminCategoryResponse from(NewsCategory category) {
        return new AdminCategoryResponse(
                category.getId(), category.getName(), category.getNameEn(), category.getNameZh(), category.getSlug(), category.getDescription(),
                category.getDescriptionEn(), category.getDescriptionZh(), null,
                category.getSortOrder(), category.getActive(), category.getCreatedAt(), category.getUpdatedAt()
        );
    }
}
