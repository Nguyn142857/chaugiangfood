package com.example.chaugiangfoodbackend.module.product.dto;

public record ProductCategoryResponse(
        Long categoryId,
        String categoryName,
        String categoryNameEn,
        Boolean isPrimary
) {
}
