package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

/**
 * Loại vỏ (Lon, Chai PET, Chai thủy tinh, ...). Loại bao bì lưu mã trong packaging_types.kind.
 * name* dùng ghép tên bao bì (VD "Lon 330ml"), unit* là đơn vị đếm (VD "24 lon/thùng").
 */
@Entity
@Table(name = "packaging_kinds")
@Getter
@Setter
@NoArgsConstructor
public class PackagingKind {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 20, unique = true)
    private String code;

    @Column(nullable = false, length = 100)
    private String name;

    @Column(name = "name_en", length = 100)
    private String nameEn;

    @Column(name = "name_zh", length = 100)
    private String nameZh;

    @Column(nullable = false, length = 30)
    private String unit;

    @Column(name = "unit_en", length = 30)
    private String unitEn;

    @Column(name = "unit_zh", length = 30)
    private String unitZh;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder = 0;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
}
