package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "product_category_mappings")
@Getter
@Setter
@NoArgsConstructor
public class ProductCategoryMapping {
    @EmbeddedId
    private ProductCategoryMappingId id;

    @Column(name = "is_primary", nullable = false)
    private Boolean primary = false;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
}
