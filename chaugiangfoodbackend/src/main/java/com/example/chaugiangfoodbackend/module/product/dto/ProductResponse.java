package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.ProductStatus;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public record ProductResponse(
        Long id, String sku, String name, String nameEn, String slug,
        String shortDescription, String shortDescriptionEn, String description, String descriptionEn,
        BigDecimal price, Integer stockQuantity, String manufacturer,
        String rawMaterials, String rawMaterialsEn, String volume, String packingSpecification,
        String safetyCertificate, String placeOfOrigin, String shelfLife, String salesLocations,
        String sellingPoints, String sellingPointsEn, String paymentTerms, String moq,
        String thumbnailUrl, Boolean isFeatured, ProductStatus status,
        LocalDateTime createdAt, LocalDateTime updatedAt
) {
    public static ProductResponse from(com.example.chaugiangfoodbackend.entity.Products product) {
        return new ProductResponse(
                product.getId(), product.getSku(), product.getName(), product.getNameEn(), product.getSlug(),
                product.getShortDescription(), product.getShortDescriptionEn(), product.getDescription(),
                product.getDescriptionEn(), product.getPrice(), product.getStockQuantity(), product.getManufacturer(),
                product.getRawMaterials(), product.getRawMaterialsEn(), product.getVolume(),
                product.getPackingSpecification(), product.getSafetyCertificate(), product.getPlaceOfOrigin(),
                product.getShelfLife(), product.getSalesLocations(), product.getSellingPoints(),
                product.getSellingPointsEn(), product.getPaymentTerms(), product.getMoq(), product.getThumbnailUrl(),
                product.getIsFeatured(), product.getStatus(), product.getCreatedAt(), product.getUpdatedAt()
        );
    }
}
