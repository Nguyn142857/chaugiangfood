package com.example.chaugiangfoodbackend.module.product.service;

import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCertification;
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
import com.example.chaugiangfoodbackend.repository.ProductCertificateLinkRepository;
import com.example.chaugiangfoodbackend.entity.CompanyCertification;
import com.example.chaugiangfoodbackend.entity.ProductCertificateLink;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicReference;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyIterable;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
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
        AtomicReference<Products> savedProduct = new AtomicReference<>();
        ProductService service = new ProductService(
                productsRepository,
                mappingRepository,
                categoryRepository,
                certificationRepository,
                companyCertificationRepository,
                productImageRepository,
                mock(ProductCertificateLinkRepository.class),
                mock(ProductSpecCatalog.class)
        );

        Category category = new Category();
        category.setId(7L);
        when(productsRepository.existsBySku("SKU-1")).thenReturn(false);
        when(productsRepository.existsBySlug("sample-product")).thenReturn(false);
        when(productsRepository.save(any(Products.class))).thenAnswer(invocation -> {
            Products product = invocation.getArgument(0);
            product.setId(12L);
            savedProduct.set(product);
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
                "SKU-1", "Sản phẩm", null, "椰子饮料", "sample-product",
                null, null, "Mô tả zh",
                null, null, "Chi tiết zh",
                null, null,
                null, null, "Quy cách zh",
                null, null, null,
                null, null, "Điểm mạnh zh",
                null, null, null, null, null, null,
                null, null,
                false, ProductStatus.DRAFT,
                List.of(new ProductCategoryRequest(7L, "Nước dừa", "Coconut Drink", true))
        );

        service.create(request);

        ProductCategoryMapping mapping = savedMapping.get();
        assertEquals(12L, mapping.getId().getProductId());
        assertEquals(7L, mapping.getId().getCategoryId());
        assertEquals(true, mapping.getPrimary());
        assertEquals("椰子饮料", savedProduct.get().getNameZh());
        assertEquals("Chi tiết zh", savedProduct.get().getDescriptionZh());
    }

    @Test
    void savesSafetyCertificateTextAndImages() {
        ProductsRepository productsRepository = mock(ProductsRepository.class);
        ProductCategoryMappingRepository mappingRepository = mock(ProductCategoryMappingRepository.class);
        CategoryRepository categoryRepository = mock(CategoryRepository.class);
        ProductCertificationRepository certificationRepository = mock(ProductCertificationRepository.class);
        ProductService service = new ProductService(
                productsRepository,
                mappingRepository,
                categoryRepository,
                certificationRepository,
                mock(CompanyCertificationRepository.class),
                mock(ProductImageRepository.class),
                mock(ProductCertificateLinkRepository.class),
                mock(ProductSpecCatalog.class)
        );
        List<ProductCertification> saved = new ArrayList<>();
        when(productsRepository.existsBySku("SKU-2")).thenReturn(false);
        when(productsRepository.existsBySlug("cert-product")).thenReturn(false);
        when(productsRepository.save(any(Products.class))).thenAnswer(invocation -> {
            Products product = invocation.getArgument(0);
            product.setId(20L);
            return product;
        });
        when(certificationRepository.findAllByProductId(20L)).thenReturn(List.of());
        when(certificationRepository.save(any(ProductCertification.class))).thenAnswer(invocation -> {
            saved.add(invocation.getArgument(0));
            return invocation.getArgument(0);
        });

        ProductRequest request = new ProductRequest(
                "SKU-2", "Sản phẩm", null, null, "cert-product",
                null, null, null,
                null, null, null,
                null, null,
                null, null, null,
                " HACCP ", List.of("/uploads/products/a.png", " ", "/uploads/products/b.png"), null,
                null, null, null,
                null, null, null, null, null, null,
                null, null,
                false, ProductStatus.DRAFT,
                null
        );

        service.create(request);

        assertEquals(3, saved.size());
        assertEquals("SAFETY", saved.get(0).getCertCode());
        assertEquals("HACCP", saved.get(0).getCertName());
        assertEquals("SAFETY_IMG_1", saved.get(1).getCertCode());
        assertEquals("/uploads/products/a.png", saved.get(1).getCertificateUrl());
        assertEquals("SAFETY_IMG_2", saved.get(2).getCertCode());
        assertEquals("/uploads/products/b.png", saved.get(2).getCertificateUrl());
        assertEquals("HACCP", saved.get(2).getCertName());
        verify(certificationRepository).flush();
    }

    @Test
    void savesCertificationLinksInChosenOrderWithoutDuplicates() {
        ProductsRepository productsRepository = mock(ProductsRepository.class);
        CompanyCertificationRepository companyRepository = mock(CompanyCertificationRepository.class);
        ProductCertificationRepository certificationRepository = mock(ProductCertificationRepository.class);
        ProductCertificateLinkRepository linkRepository = mock(ProductCertificateLinkRepository.class);
        ProductService service = new ProductService(
                productsRepository,
                mock(ProductCategoryMappingRepository.class),
                mock(CategoryRepository.class),
                certificationRepository,
                companyRepository,
                mock(ProductImageRepository.class),
                linkRepository,
                mock(ProductSpecCatalog.class)
        );
        List<ProductCertificateLink> saved = new ArrayList<>();
        when(productsRepository.existsBySku("SKU-3")).thenReturn(false);
        when(productsRepository.existsBySlug("linked")).thenReturn(false);
        when(productsRepository.save(any(Products.class))).thenAnswer(invocation -> {
            Products product = invocation.getArgument(0);
            product.setId(30L);
            return product;
        });
        when(certificationRepository.findAllByProductId(30L)).thenReturn(List.of());
        CompanyCertification haccp = new CompanyCertification();
        haccp.setId(2L);
        CompanyCertification iso = new CompanyCertification();
        iso.setId(1L);
        when(companyRepository.findAllById(List.of(2L, 1L))).thenReturn(List.of(haccp, iso));
        when(linkRepository.findAllByProductIdOrderBySortOrderAscIdAsc(30L)).thenReturn(List.of());
        when(linkRepository.save(any(ProductCertificateLink.class))).thenAnswer(invocation -> {
            saved.add(invocation.getArgument(0));
            return invocation.getArgument(0);
        });

        service.create(new ProductRequest(
                "SKU-3", "Linked", null, null, "linked",
                null, null, null, null, null, null,
                null, null, null, null, null,
                null, null, List.of(2L, 1L, 2L),
                null, null, null,
                null, null, null, null, null, null,
                null, null,
                false, ProductStatus.DRAFT,
                null
        ));

        assertEquals(2, saved.size());
        assertEquals(2L, saved.get(0).getCompanyCertificationId());
        assertEquals(1, saved.get(0).getSortOrder());
        assertEquals(1L, saved.get(1).getCompanyCertificationId());
        assertEquals(2, saved.get(1).getSortOrder());
    }
}
