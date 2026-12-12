package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.math.BigDecimal;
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

    @Column(nullable = false, length = 255)
    private String slug;

    @Column(name = "short_description", columnDefinition = "TEXT")
    private String shortDescription;

    @Column(name = "short_description_en", columnDefinition = "TEXT")
    private String shortDescriptionEn;

    @Column(columnDefinition = "LONGTEXT")
    private String description;

    @Column(name = "description_en", columnDefinition = "LONGTEXT")
    private String descriptionEn;

    // Price and inventory
    @Column(precision = 15, scale = 2)
    private BigDecimal price;

    @Column(nullable = false, length = 3)
    private String currency = "VND";

    @Column(name = "price_visibility", nullable = false, length = 10)
    private String priceVisibility = "HIDDEN";

    @Column(name = "stock_quantity", nullable = false)
    private Integer stockQuantity = 0;

    // Product details
    @Column(length = 255)
    private String manufacturer;

    @Column(name = "raw_materials", columnDefinition = "TEXT")
    private String rawMaterials;

    @Column(name = "raw_materials_en", columnDefinition = "TEXT")
    private String rawMaterialsEn;

    @Column(name = "volume_ml")
    private Integer volumeMl;

    @Column(name = "packing_specification", length = 255)
    private String packingSpecification;

    @Column(name = "packing_specification_en", length = 255)
    private String packingSpecificationEn;

    @Column(name = "place_of_origin", length = 255)
    private String placeOfOrigin;

    @Column(name = "place_of_origin_en", length = 255)
    private String placeOfOriginEn;

    @Column(name = "shelf_life_months")
    private Short shelfLifeMonths;

    @Column(name = "sales_locations", length = 255)
    private String salesLocations;

    @Column(name = "sales_locations_en", length = 255)
    private String salesLocationsEn;

    @Column(name = "selling_points", columnDefinition = "TEXT")
    private String sellingPoints;

    @Column(name = "selling_points_en", columnDefinition = "TEXT")
    private String sellingPointsEn;

    @Column(name = "payment_terms", length = 500)
    private String paymentTerms;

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

        if (stockQuantity == null) {
            stockQuantity = 0;
        }

        if (currency == null) {
            currency = "VND";
        }

        if (priceVisibility == null) {
            priceVisibility = "HIDDEN";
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
