package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ProductImage;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ProductImageRepository extends JpaRepository<ProductImage, Long> {
    List<ProductImage> findAllByProductIdOrderBySortOrderAscIdAsc(Long productId);
    List<ProductImage> findAllByProductIdIn(List<Long> productIds);
}
