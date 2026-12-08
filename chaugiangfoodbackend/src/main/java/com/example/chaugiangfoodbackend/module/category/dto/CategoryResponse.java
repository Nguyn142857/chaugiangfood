package com.example.chaugiangfoodbackend.module.category.dto;

import com.example.chaugiangfoodbackend.entity.Category;

public record CategoryResponse(Long id, String name, String nameEn, String slug,
                               String description, String descriptionEn, String imageUrl,
                               Integer sortOrder) {
    public static CategoryResponse from(Category category) {
        return new CategoryResponse(category.getId(), category.getName(), category.getNameEn(),
                category.getSlug(), category.getDescription(), category.getDescriptionEn(),
                category.getImageUrl(), category.getSortOrder());
    }
}
