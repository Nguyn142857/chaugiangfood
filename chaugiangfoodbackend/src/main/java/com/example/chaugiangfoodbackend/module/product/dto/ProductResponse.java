package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCertification;
import com.example.chaugiangfoodbackend.entity.CompanyCertification;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

public record ProductResponse(
        Long id, String sku, String name, String nameEn, String slug,
        String shortDescription, String shortDescriptionEn, String description, String descriptionEn,
        String manufacturer, String rawMaterials, String rawMaterialsEn, Integer volumeMl,
        String volume, String packingSpecification, String packingSpecificationEn,
        String placeOfOrigin, String placeOfOriginEn, Integer shelfLifeMonths, String shelfLife,
        String salesLocations, String salesLocationsEn, String sellingPoints, String sellingPointsEn,
        String paymentTerms, Integer moqQuantity, String moqUnit, String moq,
        String thumbnailUrl, String safetyCertificate, String productSafetyCertificate,
        Boolean isFeatured, ProductStatus status,
        List<ProductCategoryResponse> categories,
        List<String> additionalImageUrls,
        LocalDateTime createdAt, LocalDateTime updatedAt
) {
    public ProductResponse(
            Long id,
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
            String safetyCertificate,
            String productSafetyCertificate,
            Boolean isFeatured,
            ProductStatus status,
            List<ProductCategoryResponse> categories,
            List<String> additionalImageUrls,
            LocalDateTime createdAt,
            LocalDateTime updatedAt
    ) {
        this.id = id;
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
        this.safetyCertificate = safetyCertificate;
        this.productSafetyCertificate = productSafetyCertificate;
        this.isFeatured = isFeatured;
        this.status = status;
        this.categories = categories == null ? List.of() : List.copyOf(categories);
        this.additionalImageUrls = additionalImageUrls == null ? List.of() : List.copyOf(additionalImageUrls);
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static ProductResponse from(
            com.example.chaugiangfoodbackend.entity.Products product,
            List<ProductCategoryMapping> mappings,
            Map<Long, Category> categoriesById,
            List<ProductCertification> certifications,
            List<CompanyCertification> companyCertifications,
            List<String> additionalImageUrls
    ) {
        return new ProductResponse(
                product.getId(), product.getSku(), product.getName(), product.getNameEn(), product.getSlug(),
                product.getShortDescription(), product.getShortDescriptionEn(), product.getDescription(),
                product.getDescriptionEn(), product.getManufacturer(),
                product.getRawMaterials(), product.getRawMaterialsEn(), product.getVolumeMl(),
                formatVolume(product.getVolumeMl()), product.getPackingSpecification(),
                product.getPackingSpecificationEn(), product.getPlaceOfOrigin(),
                product.getPlaceOfOriginEn(), product.getShelfLifeMonths() == null
                        ? null : product.getShelfLifeMonths().intValue(),
                formatShelfLife(product.getShelfLifeMonths() == null
                        ? null : product.getShelfLifeMonths().intValue()), product.getSalesLocations(),
                product.getSalesLocationsEn(), product.getSellingPoints(), product.getSellingPointsEn(),
                product.getPaymentTerms(), product.getMoqQuantity(), product.getMoqUnit(),
                formatMoq(product.getMoqQuantity(), product.getMoqUnit()), product.getThumbnailUrl(),
                formatSafetyCertificates(certifications, companyCertifications),
                formatProductSafetyCertificate(certifications),
                product.getIsFeatured(), product.getStatus(),
                mappings.stream().map(mapping -> {
                    Category category = categoriesById.get(mapping.getId().getCategoryId());
                    return new ProductCategoryResponse(
                            mapping.getId().getCategoryId(),
                            category == null ? null : category.getName(),
                            category == null ? null : category.getNameEn(),
                            mapping.getPrimary()
                    );
                }).toList(),
                additionalImageUrls,
                product.getCreatedAt(), product.getUpdatedAt()
        );
    }

    private static String formatVolume(Integer volumeMl) {
        return volumeMl == null ? null : volumeMl + "ml";
    }

    private static String formatShelfLife(Integer shelfLifeMonths) {
        return shelfLifeMonths == null ? null : shelfLifeMonths + " tháng";
    }

    private static String formatMoq(Integer quantity, String unit) {
        if (quantity == null) return null;
        return quantity + (unit == null || unit.isBlank() ? "" : " " + unit);
    }

    private static String formatSafetyCertificates(
            List<ProductCertification> certifications,
            List<CompanyCertification> companyCertifications
    ) {
        return java.util.stream.Stream.concat(
                        certifications.stream().map(certification -> certification.getCertName()),
                        companyCertifications.stream().map(certification -> certification.getCertName())
                )
                .filter(name -> name != null && !name.isBlank())
                .distinct()
                .collect(java.util.stream.Collectors.joining(", "));
    }

    private static String formatProductSafetyCertificate(List<ProductCertification> certifications) {
        return certifications.stream()
                .filter(certification -> "SAFETY".equals(certification.getCertCode()))
                .map(ProductCertification::getCertName)
                .filter(name -> name != null && !name.isBlank())
                .distinct()
                .collect(java.util.stream.Collectors.joining(", "));
    }
}
