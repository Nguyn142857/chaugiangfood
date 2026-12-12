package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMappingId;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface ProductCategoryMappingRepository
        extends JpaRepository<ProductCategoryMapping, ProductCategoryMappingId> {
    List<ProductCategoryMapping> findAllById_ProductId(Long productId);

    List<ProductCategoryMapping> findAllById_ProductIdIn(Collection<Long> productIds);
    boolean existsById_CategoryId(Long categoryId);
}
