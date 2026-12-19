package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

/**
 * Sản phẩm dùng chứng nhận nào trong thư viện chứng nhận (bảng company_certifications).
 * Ảnh chứng nhận chỉ tải lên một lần ở thư viện; sản phẩm chỉ lưu liên kết.
 */
@Entity
@Table(name = "product_certificate_links")
@Getter
@Setter
@NoArgsConstructor
public class ProductCertificateLink {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "product_id", nullable = false)
    private Long productId;

    @Column(name = "company_certification_id", nullable = false)
    private Long companyCertificationId;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder = 0;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
}
