package com.example.chaugiangfoodbackend.module.product.service;

import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Products;
import com.example.chaugiangfoodbackend.module.product.dto.ProductCategoryRequest;
import com.example.chaugiangfoodbackend.module.product.dto.ProductRequest;
import com.example.chaugiangfoodbackend.repository.CategoryRepository;
import com.example.chaugiangfoodbackend.repository.ProductCategoryMappingRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import com.example.chaugiangfoodbackend.repository.ProductCertificationRepository;
import com.example.chaugiangfoodbackend.repository.CompanyCertificationRepository;
import com.example.chaugiangfoodbackend.repository.ProductImageRepository;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.concurrent.atomic.AtomicReference;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyIterable;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class ProductServiceTest {
    @Test
    void savesPrimaryProductCategoryMapping() {
        ProductsRepository productsRepository = mock(ProductsRepository.class);
        ProductCategoryMappingRepository mappingRepository = mock(ProductCategoryMappingRepository.class);
        CategoryRepository categoryRepository = mock(CategoryRepository.class);
        ProductCertificationRepository certificationRepository = mock(ProductCertificationRepository.class);
        CompanyCertificationRepository companyCertificationRepository = mock(CompanyCertificationRepository.class);
        ProductImageRepository productImageRepository = mock(ProductImageRepository.class);
        AtomicReference<ProductCategoryMapping> savedMapping = new AtomicReference<>();
        ProductService service = new ProductService(
                productsRepository,
                mappingRepository,
                categoryRepository,
                certificationRepository,
                companyCertificationRepository,
                productImageRepository
        );

        Category category = new Category();
        category.setId(7L);
        when(productsRepository.existsBySku("SKU-1")).thenReturn(false);
        when(productsRepository.existsBySlug("sample-product")).thenReturn(false);
        when(productsRepository.save(any(Products.class))).thenAnswer(invocation -> {
            Products product = invocation.getArgument(0);
            product.setId(12L);
            return product;
        });
        when(categoryRepository.findAllById(anyIterable())).thenReturn(List.of(category));
        when(mappingRepository.findAllById_ProductId(12L)).thenReturn(List.of());
        when(certificationRepository.findAllByProductId(12L)).thenReturn(List.of());
        doAnswer(invocation -> {
            Iterable<ProductCategoryMapping> mappings = invocation.getArgument(0);
            savedMapping.set(mappings.iterator().next());
            return mappings;
        }).when(mappingRepository).saveAll(anyIterable());

        ProductRequest request = new ProductRequest(
                "SKU-1", "Sản phẩm", null, "sample-product",
                null, null, null, null,
                null, null, null,
                null, null,
                null, null, null,
                null, null,
                null, null,
                null, null,
                null, null, null,
                null, null, null, null,
                null, false, ProductStatus.DRAFT,
                List.of(new ProductCategoryRequest(7L, "Nước dừa", "Coconut Drink", true))
        );

        service.create(request);

        ProductCategoryMapping mapping = savedMapping.get();
        assertEquals(12L, mapping.getId().getProductId());
        assertEquals(7L, mapping.getId().getCategoryId());
        assertEquals(true, mapping.getPrimary());
    }
}
