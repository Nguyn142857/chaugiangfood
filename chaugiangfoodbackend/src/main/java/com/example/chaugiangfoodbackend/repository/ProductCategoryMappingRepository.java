package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMappingId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface ProductCategoryMappingRepository
        extends JpaRepository<ProductCategoryMapping, ProductCategoryMappingId> {
    List<ProductCategoryMapping> findAllById_ProductId(Long productId);

    List<ProductCategoryMapping> findAllById_ProductIdIn(Collection<Long> productIds);
    List<ProductCategoryMapping> findAllById_CategoryId(Long categoryId);

    @Query("""
            select case when count(mapping) > 0 then true else false end
            from ProductCategoryMapping mapping
            join Products product on product.id = mapping.id.productId
            where mapping.id.categoryId = :categoryId and product.deletedAt is null
            """)
    boolean existsActiveProductMappingByCategoryId(@Param("categoryId") Long categoryId);
}
