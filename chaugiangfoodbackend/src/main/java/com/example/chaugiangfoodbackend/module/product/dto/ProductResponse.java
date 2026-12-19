package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.CompanyCertification;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCertification;
import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Products;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public record ProductResponse(
        Long id,
        String sku,
        String name,
        String nameEn,
        String nameZh,
        String slug,
        String shortDescription,
        String shortDescriptionEn,
        String shortDescriptionZh,
        String description,
        String descriptionEn,
        String descriptionZh,
        Integer volumeMl,
        String volume,
        String packingSpecification,
        String packingSpecificationEn,
        String packingSpecificationZh,
        String sellingPoints,
        String sellingPointsEn,
        String sellingPointsZh,
        String packagingType,
        String productionModel,
        Integer shelfLifeMonths,
        Integer moqQuantity,
        String moqUnit,
        String moq,
        String thumbnailUrl,
        /** Tên các chứng nhận đã chọn từ thư viện + phần chữ admin nhập thêm. */
        String safetyCertificate,
        /** Chứng nhận an toàn riêng của sản phẩm (chữ admin đã nhập). */
        String productSafetyCertificate,
        /** Ảnh chứng nhận an toàn riêng của sản phẩm. */
        List<String> safetyCertificateImageUrls,
        /** Chứng nhận đã chọn từ thư viện (tên + ảnh dùng chung). */
        List<ProductCertificateResponse> certifications,
        Boolean isFeatured,
        ProductStatus status,
        List<ProductCategoryResponse> categories,
        List<String> additionalImageUrls,
        LocalDateTime createdAt,
        LocalDateTime updatedAt
) {
    public ProductResponse {
        safetyCertificateImageUrls = safetyCertificateImageUrls == null ? List.of() : List.copyOf(safetyCertificateImageUrls);
        certifications = certifications == null ? List.of() : List.copyOf(certifications);
        categories = categories == null ? List.of() : List.copyOf(categories);
        additionalImageUrls = additionalImageUrls == null ? List.of() : List.copyOf(additionalImageUrls);
    }

    public static ProductResponse from(
            Products product,
            List<ProductCategoryMapping> mappings,
            Map<Long, Category> categoriesById,
            List<ProductCertification> certifications,
            List<CompanyCertification> selectedCertifications,
            List<String> additionalImageUrls
    ) {
        return new ProductResponse(
                product.getId(),
                product.getSku(),
                product.getName(),
                product.getNameEn(),
                product.getNameZh(),
                product.getSlug(),
                product.getShortDescription(),
                product.getShortDescriptionEn(),
                product.getShortDescriptionZh(),
                product.getDescription(),
                product.getDescriptionEn(),
                product.getDescriptionZh(),
                product.getVolumeMl(),
                formatVolume(product.getVolumeMl()),
                product.getPackingSpecification(),
                product.getPackingSpecificationEn(),
                product.getPackingSpecificationZh(),
                product.getSellingPoints(),
                product.getSellingPointsEn(),
                product.getSellingPointsZh(),
                product.getPackagingType(),
                product.getProductionModel(),
                product.getShelfLifeMonths(),
                product.getMoqQuantity(),
                product.getMoqUnit(),
                formatMoq(product.getMoqQuantity(), product.getMoqUnit()),
                product.getThumbnailUrl(),
                formatSafetyCertificates(certifications, selectedCertifications),
                formatProductSafetyCertificate(certifications),
                safetyCertificateImageUrls(certifications),
                selectedCertifications.stream().map(ProductCertificateResponse::from).toList(),
                product.getIsFeatured(),
                product.getStatus(),
                mappings.stream().map(mapping -> {
                    Category category = categoriesById.get(mapping.getId().getCategoryId());
                    return new ProductCategoryResponse(
                            mapping.getId().getCategoryId(),
                            category == null ? null : category.getName(),
                            category == null ? null : category.getNameEn(),
                            category == null ? null : category.getNameZh(),
                            mapping.getPrimary()
                    );
                }).toList(),
                additionalImageUrls,
                product.getCreatedAt(),
                product.getUpdatedAt()
        );
    }

    private static String formatVolume(Integer volumeMl) {
        return volumeMl == null ? null : volumeMl + "ml";
    }

    private static String formatMoq(Integer quantity, String unit) {
        if (quantity == null) return null;
        return quantity + (unit == null || unit.isBlank() ? "" : " " + unit);
    }

    private static String formatSafetyCertificates(
            List<ProductCertification> certifications,
            List<CompanyCertification> selectedCertifications
    ) {
        return Stream.concat(
                        selectedCertifications.stream().map(CompanyCertification::getCertName),
                        certifications.stream()
                                .filter(certification -> !ProductCertificationCodes.isSafetyImage(certification.getCertCode()))
                                .map(ProductCertification::getCertName)
                )
                // Phần chữ có thể chứa nhiều tên, cách nhau bằng dấu phẩy: tách ra để bỏ tên trùng
                .filter(name -> name != null && !name.isBlank())
                .flatMap(name -> Stream.of(name.split(",")))
                .map(String::trim)
                .filter(name -> !name.isEmpty())
                .distinct()
                .collect(Collectors.joining(", "));
    }

    private static String formatProductSafetyCertificate(List<ProductCertification> certifications) {
        return certifications.stream()
                .filter(certification -> ProductCertificationCodes.SAFETY.equals(certification.getCertCode()))
                .map(ProductCertification::getCertName)
                .filter(name -> name != null && !name.isBlank())
                .distinct()
                .collect(Collectors.joining(", "));
    }

    private static List<String> safetyCertificateImageUrls(List<ProductCertification> certifications) {
        return certifications.stream()
                .filter(certification -> ProductCertificationCodes.isSafetyImage(certification.getCertCode()))
                .sorted(java.util.Comparator.comparingInt(
                        certification -> ProductCertificationCodes.safetyImageOrder(certification.getCertCode())))
                .map(ProductCertification::getCertificateUrl)
                .filter(url -> url != null && !url.isBlank())
                .toList();
    }
}
