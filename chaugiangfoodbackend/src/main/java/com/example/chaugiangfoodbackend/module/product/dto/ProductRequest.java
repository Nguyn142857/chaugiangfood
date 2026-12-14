package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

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
        @Size(max = 255) String manufacturer,
        String rawMaterials,
        String rawMaterialsEn,
        @PositiveOrZero Integer volumeMl,
        @Size(max = 100) String volume,
        @Size(max = 255) String packingSpecification,
        @Size(max = 255) String packingSpecificationEn,
        @Size(max = 150) String safetyCertificate,
        @Size(max = 255) String placeOfOrigin,
        @Size(max = 255) String placeOfOriginEn,
        @PositiveOrZero Integer shelfLifeMonths,
        @Size(max = 150) String shelfLife,
        String salesLocations,
        @Size(max = 255) String salesLocationsEn,
        String sellingPoints,
        String sellingPointsEn,
        @Size(max = 500) String paymentTerms,
        @PositiveOrZero Integer moqQuantity,
        @Size(max = 50) String moqUnit,
        @Size(max = 100) String moq,
        @Size(max = 500) String thumbnailUrl,
        @Size(max = 20) List<@Size(max = 500) String> additionalImageUrls,
        @NotNull Boolean isFeatured,
        @NotNull ProductStatus status,
        @Size(max = 20) List<@Valid ProductCategoryRequest> categories
) {
    public ProductRequest(
            String sku,
            String name,
            String nameEn,
            String slug,
            String shortDescription,
            String shortDescriptionEn,
            String description,
            String descriptionEn,
            String manufacturer,
            String rawMaterials,
            String rawMaterialsEn,
            Integer volumeMl,
            String volume,
            String packingSpecification,
            String packingSpecificationEn,
            String safetyCertificate,
            String placeOfOrigin,
            String placeOfOriginEn,
            Integer shelfLifeMonths,
            String shelfLife,
            String salesLocations,
            String salesLocationsEn,
            String sellingPoints,
            String sellingPointsEn,
            String paymentTerms,
            Integer moqQuantity,
            String moqUnit,
            String moq,
            String thumbnailUrl,
            List<String> additionalImageUrls,
            Boolean isFeatured,
            ProductStatus status,
            List<ProductCategoryRequest> categories
    ) {
        this.sku = sku;
        this.name = name;
        this.nameEn = nameEn;
        this.slug = slug;
        this.shortDescription = shortDescription;
        this.shortDescriptionEn = shortDescriptionEn;
        this.description = description;
        this.descriptionEn = descriptionEn;
        this.manufacturer = manufacturer;
        this.rawMaterials = rawMaterials;
        this.rawMaterialsEn = rawMaterialsEn;
        this.volumeMl = volumeMl;
        this.volume = volume;
        this.packingSpecification = packingSpecification;
        this.packingSpecificationEn = packingSpecificationEn;
        this.safetyCertificate = safetyCertificate;
        this.placeOfOrigin = placeOfOrigin;
        this.placeOfOriginEn = placeOfOriginEn;
        this.shelfLifeMonths = shelfLifeMonths;
        this.shelfLife = shelfLife;
        this.salesLocations = salesLocations;
        this.salesLocationsEn = salesLocationsEn;
        this.sellingPoints = sellingPoints;
        this.sellingPointsEn = sellingPointsEn;
        this.paymentTerms = paymentTerms;
        this.moqQuantity = moqQuantity;
        this.moqUnit = moqUnit;
        this.moq = moq;
        this.thumbnailUrl = thumbnailUrl;
        this.additionalImageUrls = additionalImageUrls;
        this.isFeatured = isFeatured;
        this.status = status;
        this.categories = categories;
    }
}
