package com.example.chaugiangfoodbackend.module.category.dto;

import com.example.chaugiangfoodbackend.entity.Category;

public record CategoryResponse(Long id, String name, String nameEn, String slug,
                               String nameZh,
                               String description, String descriptionEn, String descriptionZh,
                               String imageUrl,
                               Integer sortOrder) {
    public static CategoryResponse from(Category category) {
        return new CategoryResponse(category.getId(), category.getName(), category.getNameEn(),
                category.getSlug(), category.getNameZh(),
                category.getDescription(), category.getDescriptionEn(),
                category.getDescriptionZh(),
                category.getImageUrl(), category.getSortOrder());
    }
}
