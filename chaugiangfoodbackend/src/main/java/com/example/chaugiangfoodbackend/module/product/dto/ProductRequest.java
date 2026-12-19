package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

import java.util.List;

/**
 * Dữ liệu sản phẩm admin gửi lên khi tạo / cập nhật.
 * Chứng nhận an toàn: chọn từ thư viện chứng nhận (certificationIds, không cần tải ảnh lại),
 * điền thêm chữ (safetyCertificate) và/hoặc ảnh riêng của sản phẩm (safetyCertificateImageUrls).
 * certificationIds = null thì giữ nguyên các chứng nhận đã chọn.
 */
public record ProductRequest(
        @NotBlank @Size(max = 100) String sku,
        @NotBlank @Size(max = 255) String name,
        @Size(max = 255) String nameEn,
        @Size(max = 255) String nameZh,
        @NotBlank @Size(max = 255) String slug,
        String shortDescription,
        String shortDescriptionEn,
        String shortDescriptionZh,
        String description,
        String descriptionEn,
        String descriptionZh,
        @Positive Integer volumeMl,
        @Size(max = 100) String volume,
        @Size(max = 255) String packingSpecification,
        @Size(max = 255) String packingSpecificationEn,
        @Size(max = 255) String packingSpecificationZh,
        @Size(max = 150) String safetyCertificate,
        @Size(max = 10) List<@Size(max = 500) String> safetyCertificateImageUrls,
        @Size(max = 30) List<@NotNull Long> certificationIds,
        String sellingPoints,
        String sellingPointsEn,
        String sellingPointsZh,
        @Size(max = 30) String packagingType,
        @Size(max = 20) String productionModel,
        Integer shelfLifeMonths,
        @Positive Integer moqQuantity,
        @Size(max = 50) String moqUnit,
        @Size(max = 100) String moq,
        @Size(max = 500) String thumbnailUrl,
        @Size(max = 20) List<@Size(max = 500) String> additionalImageUrls,
        @NotNull Boolean isFeatured,
        @NotNull ProductStatus status,
        @Size(max = 20) List<@Valid ProductCategoryRequest> categories
) {
}
