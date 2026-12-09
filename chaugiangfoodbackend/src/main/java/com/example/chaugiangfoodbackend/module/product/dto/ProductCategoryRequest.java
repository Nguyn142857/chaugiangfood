package com.example.chaugiangfoodbackend.module.product.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record ProductCategoryRequest(
        @NotNull Long categoryId,
        @Size(max = 255) String categoryName,
        @Size(max = 255) String categoryNameEn,
        Boolean isPrimary
) {
}
