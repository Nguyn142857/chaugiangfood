package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

public record ProductResponse(
        Long id, String sku, String name, String nameEn, String slug,
        String shortDescription, String shortDescriptionEn, String description, String descriptionEn,
        BigDecimal price, Integer stockQuantity, String manufacturer,
        String rawMaterials, String rawMaterialsEn, String volume, String packingSpecification,
        String safetyCertificate, String placeOfOrigin, String shelfLife, String salesLocations,
        String sellingPoints, String sellingPointsEn, String paymentTerms, String moq,
        String thumbnailUrl, Boolean isFeatured, ProductStatus status,
        List<ProductCategoryResponse> categories,
        LocalDateTime createdAt, LocalDateTime updatedAt
) {
    public static ProductResponse from(
            com.example.chaugiangfoodbackend.entity.Products product,
            List<ProductCategoryMapping> mappings,
            Map<Long, Category> categoriesById
    ) {
        return new ProductResponse(
                product.getId(), product.getSku(), product.getName(), product.getNameEn(), product.getSlug(),
                product.getShortDescription(), product.getShortDescriptionEn(), product.getDescription(),
                product.getDescriptionEn(), product.getPrice(), product.getStockQuantity(), product.getManufacturer(),
                product.getRawMaterials(), product.getRawMaterialsEn(), product.getVolume(),
                product.getPackingSpecification(), product.getSafetyCertificate(), product.getPlaceOfOrigin(),
                product.getShelfLife(), product.getSalesLocations(), product.getSellingPoints(),
                product.getSellingPointsEn(), product.getPaymentTerms(), product.getMoq(), product.getThumbnailUrl(),
                product.getIsFeatured(), product.getStatus(),
                mappings.stream().map(mapping -> {
                    Category category = categoriesById.get(mapping.getId().getCategoryId());
                    return new ProductCategoryResponse(
                            mapping.getId().getCategoryId(),
                            mapping.getCategoryName() == null && category != null
                                    ? category.getName() : mapping.getCategoryName(),
                            mapping.getCategoryNameEn() == null && category != null
                                    ? category.getNameEn() : mapping.getCategoryNameEn(),
                            mapping.getPrimary()
                    );
                }).toList(),
                product.getCreatedAt(), product.getUpdatedAt()
        );
    }
}
