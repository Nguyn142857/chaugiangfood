package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

/** Một mốc hạn sử dụng (số tháng) admin được chọn cho sản phẩm; sản phẩm lưu số tháng trong products.shelf_life_months. */
@Entity
@Table(name = "shelf_life_options")
@Getter
@Setter
@NoArgsConstructor
public class ShelfLifeOption {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private Integer months;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;
}
