package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Loại lon / chai dùng cho quy cách đóng gói B2B và MOQ (bảng packaging_types).
 * Sản phẩm tham chiếu bằng mã (products.packaging_type = code).
 */
@Entity
@Table(name = "packaging_types")
@Getter
@Setter
@NoArgsConstructor
public class PackagingType {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 30, unique = true)
    private String code;

    /** Mã loại vỏ (packaging_kinds.code), VD can, pet */
    @Column(nullable = false, length = 20)
    private String kind;

    /** Mã chất liệu (packaging_materials.code), VD aluminium, pet; loại vỏ (kind) suy ra từ chất liệu */
    @Column(nullable = false, length = 20)
    private String material;

    @Column(name = "size_ml", nullable = false)
    private Integer sizeMl;

    /** Mã kiểu (packaging_styles.code), VD slim, sleek; null nếu không có kiểu */
    @Column(length = 20)
    private String style;

    /** 20 hoặc 40 (feet); null khi chưa có số liệu container */
    @Column(name = "container_feet")
    private Integer containerFeet;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder = 0;

    /** Các cách đóng thùng, theo thứ tự hiển thị */
    @ElementCollection
    @CollectionTable(name = "packaging_type_options", joinColumns = @JoinColumn(name = "packaging_type_id"))
    @OrderColumn(name = "sort_order")
    private List<PackagingOption> options = new ArrayList<>();

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
}
