package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.List;

public record ProductRequest(
        @NotBlank @Size(max = 100) String sku,
        @NotBlank @Size(max = 255) String name,
        @Size(max = 255) String nameEn,
        @NotBlank @Size(max = 255) String slug,
        String shortDescription,
        String shortDescriptionEn,
        String description,
        String descriptionEn,
        @DecimalMin("0.00") BigDecimal price,
        @NotNull @PositiveOrZero Integer stockQuantity,
        @Size(max = 255) String manufacturer,
        String rawMaterials,
        String rawMaterialsEn,
        @Size(max = 100) String volume,
        @Size(max = 255) String packingSpecification,
        @Size(max = 500) String safetyCertificate,
        @Size(max = 255) String placeOfOrigin,
        @Size(max = 150) String shelfLife,
        String salesLocations,
        String sellingPoints,
        String sellingPointsEn,
        @Size(max = 500) String paymentTerms,
        @Size(max = 100) String moq,
        @Size(max = 500) String thumbnailUrl,
        @NotNull Boolean isFeatured,
        @NotNull ProductStatus status,
        @Size(max = 20) List<@Valid ProductCategoryRequest> categories
) {}
