package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDateTime;

@Entity
@Table(
        name = "products",
        uniqueConstraints = {
                @UniqueConstraint(name = "uq_products_sku", columnNames = "sku"),
                @UniqueConstraint(name = "uq_products_slug", columnNames = "slug")
        },
        indexes = {
                @Index(name = "idx_products_status_created", columnList = "status, created_at"),
                @Index(name = "idx_products_featured", columnList = "is_featured, status"),
                @Index(name = "idx_products_name", columnList = "name")
        }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Products {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Product information
    @Column(nullable = false, length = 100)
    private String sku;

    @Column(nullable = false, length = 255)
    private String name;

    @Column(name = "name_en", length = 255)
    private String nameEn;

    @Column(name = "name_zh", length = 255)
    private String nameZh;

    @Column(nullable = false, length = 255)
    private String slug;

    @Column(name = "short_description", columnDefinition = "TEXT")
    private String shortDescription;

    @Column(name = "short_description_en", columnDefinition = "TEXT")
    private String shortDescriptionEn;

    @Column(name = "short_description_zh", columnDefinition = "TEXT")
    private String shortDescriptionZh;

    @Column(columnDefinition = "LONGTEXT")
    private String description;

    @Column(name = "description_en", columnDefinition = "LONGTEXT")
    private String descriptionEn;

    @Column(name = "description_zh", columnDefinition = "LONGTEXT")
    private String descriptionZh;

    // Product details
    @Column(name = "volume_ml")
    private Integer volumeMl;

    @Column(name = "packing_specification", length = 255)
    private String packingSpecification;

    @Column(name = "packing_specification_en", length = 255)
    private String packingSpecificationEn;

    @Column(name = "packing_specification_zh", length = 255)
    private String packingSpecificationZh;

    @Column(name = "selling_points", columnDefinition = "TEXT")
    private String sellingPoints;

    @Column(name = "selling_points_en", columnDefinition = "TEXT")
    private String sellingPointsEn;

    @Column(name = "selling_points_zh", columnDefinition = "TEXT")
    private String sellingPointsZh;

    /** Loại bao bì theo bảng quy cách B2B (VD: CAN_330_SLEEK); quyết định quy cách đóng gói và MOQ. */
    @Column(name = "packaging_type", length = 30)
    private String packagingType;

    /** Nguyên liệu / công thức: OEM, ODM hoặc OEM_ODM. */
    @Column(name = "production_model", length = 20)
    private String productionModel;

    /** Hạn sử dụng (tháng): 12, 18 hoặc 24. */
    @Column(name = "shelf_life_months")
    private Integer shelfLifeMonths;

    @Column(name = "moq_quantity")
    private Integer moqQuantity;

    @Column(name = "moq_unit", length = 50)
    private String moqUnit;

    @Column(name = "thumbnail_url", length = 500)
    private String thumbnailUrl;

    // Status
    @Column(name = "is_featured", nullable = false)
    private Boolean isFeatured = false;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private ProductStatus status = ProductStatus.DRAFT;

    // User references
    @Column(name = "created_by")
    private Long createdBy;

    @Column(name = "updated_by")
    private Long updatedBy;

    // Timestamps
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @Column(name = "deleted_at")
    private LocalDateTime deletedAt;

    @PrePersist
    protected void onCreate() {
        LocalDateTime now = LocalDateTime.now();

        if (createdAt == null) {
            createdAt = now;
        }

        if (updatedAt == null) {
            updatedAt = now;
        }

        if (isFeatured == null) {
            isFeatured = false;
        }

        if (status == null) {
            status = ProductStatus.DRAFT;
        }
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
