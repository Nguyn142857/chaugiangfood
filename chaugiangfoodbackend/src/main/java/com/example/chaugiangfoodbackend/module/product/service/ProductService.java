package com.example.chaugiangfoodbackend.module.product.service;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMappingId;
import com.example.chaugiangfoodbackend.entity.Products;
import com.example.chaugiangfoodbackend.common.PageResponse;
import com.example.chaugiangfoodbackend.module.product.dto.ProductCategoryRequest;
import com.example.chaugiangfoodbackend.module.product.dto.ProductResponse;
import com.example.chaugiangfoodbackend.module.product.dto.ProductRequest;
import com.example.chaugiangfoodbackend.repository.CategoryRepository;
import com.example.chaugiangfoodbackend.repository.ProductCategoryMappingRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
public class ProductService {
    private final ProductsRepository productsRepository;
    private final ProductCategoryMappingRepository productCategoryMappingRepository;
    private final CategoryRepository categoryRepository;

    public ProductService(
            ProductsRepository productsRepository,
            ProductCategoryMappingRepository productCategoryMappingRepository,
            CategoryRepository categoryRepository
    ) {
        this.productsRepository = productsRepository;
        this.productCategoryMappingRepository = productCategoryMappingRepository;
        this.categoryRepository = categoryRepository;
    }

    @Transactional(readOnly = true)
    public Page<Products> search(String keyword, ProductStatus status, Boolean featured, Long categoryId,
                                 Pageable pageable) {
        String normalizedKeyword = keyword == null || keyword.isBlank() ? null : keyword.trim();
        return productsRepository.search(normalizedKeyword, status, featured, categoryId, pageable);
    }

    @Transactional(readOnly = true)
    public Products getById(Long id) {
        return productsRepository.findByIdAndDeletedAtIsNull(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
    }

    @Transactional(readOnly = true)
    public Products getBySlug(String slug) {
        return productsRepository.findBySlugAndDeletedAtIsNull(slug)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found"));
    }

    @Transactional(readOnly = true)
    public ProductResponse toResponse(Products product) {
        List<ProductCategoryMapping> mappings =
                productCategoryMappingRepository.findAllById_ProductId(product.getId());
        return ProductResponse.from(product, mappings, findCategoriesById(mappings));
    }

    @Transactional(readOnly = true)
    public PageResponse<ProductResponse> toResponsePage(Page<Products> products) {
        List<Long> productIds = products.getContent().stream().map(Products::getId).toList();
        List<ProductCategoryMapping> mappings = productIds.isEmpty()
                ? List.of()
                : productCategoryMappingRepository.findAllById_ProductIdIn(productIds);
        Map<Long, List<ProductCategoryMapping>> mappingsByProduct = mappings.stream()
                .collect(Collectors.groupingBy(mapping -> mapping.getId().getProductId()));
        Map<Long, Category> categoriesById = findCategoriesById(mappings);
        return PageResponse.from(products, product ->
                ProductResponse.from(
                        product,
                        mappingsByProduct.getOrDefault(product.getId(), List.of()),
                        categoriesById
                )
        );
    }

    @Transactional
    public Products create(ProductRequest request) {
        if (productsRepository.existsBySku(request.sku())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "SKU already exists");
        }
        if (productsRepository.existsBySlug(request.slug())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Slug already exists");
        }
        Products product = new Products();
        apply(product, request);
        Products savedProduct = productsRepository.save(product);
        replaceCategories(savedProduct, request.categories());
        return savedProduct;
    }

    @Transactional
    public Products update(Long id, ProductRequest request) {
        Products product = getById(id);
        if (productsRepository.existsBySku(request.sku()) && !product.getSku().equals(request.sku())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "SKU already exists");
        }
        if (productsRepository.existsBySlug(request.slug()) && !product.getSlug().equals(request.slug())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Slug already exists");
        }
        apply(product, request);
        Products savedProduct = productsRepository.save(product);
        replaceCategories(savedProduct, request.categories());
        return savedProduct;
    }

    @Transactional
    public void softDelete(Long id) {
        Products product = getById(id);
        product.setDeletedAt(LocalDateTime.now());
        productsRepository.save(product);
    }

    private void apply(Products product, ProductRequest request) {
        product.setSku(request.sku());
        product.setName(request.name());
        product.setNameEn(request.nameEn());
        product.setSlug(request.slug());
        product.setShortDescription(request.shortDescription());
        product.setShortDescriptionEn(request.shortDescriptionEn());
        product.setDescription(request.description());
        product.setDescriptionEn(request.descriptionEn());
        product.setPrice(request.price());
        product.setStockQuantity(request.stockQuantity());
        product.setManufacturer(request.manufacturer());
        product.setRawMaterials(request.rawMaterials());
        product.setRawMaterialsEn(request.rawMaterialsEn());
        product.setVolume(request.volume());
        product.setPackingSpecification(request.packingSpecification());
        product.setSafetyCertificate(request.safetyCertificate());
        product.setPlaceOfOrigin(request.placeOfOrigin());
        product.setShelfLife(request.shelfLife());
        product.setSalesLocations(request.salesLocations());
        product.setSellingPoints(request.sellingPoints());
        product.setSellingPointsEn(request.sellingPointsEn());
        product.setPaymentTerms(request.paymentTerms());
        product.setMoq(request.moq());
        product.setThumbnailUrl(request.thumbnailUrl());
        product.setIsFeatured(request.isFeatured());
        product.setStatus(request.status());
    }

    private void replaceCategories(Products product, List<ProductCategoryRequest> categories) {
        if (categories == null) return;

        Set<Long> categoryIds = new HashSet<>();
        long primaryCount = categories.stream()
                .filter(category -> Boolean.TRUE.equals(category.isPrimary()))
                .count();
        for (ProductCategoryRequest category : categories) {
            if (!categoryIds.add(category.categoryId())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Duplicate product category");
            }
        }
        if (primaryCount > 1) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Only one product category can be primary");
        }
        if (categoryRepository.findAllById(categoryIds).size() != categoryIds.size()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Product category not found");
        }

        List<ProductCategoryMapping> existing =
                productCategoryMappingRepository.findAllById_ProductId(product.getId());
        productCategoryMappingRepository.deleteAll(existing);

        List<ProductCategoryMapping> mappings = categories.stream()
                .map(category -> {
                    ProductCategoryMappingId id = new ProductCategoryMappingId();
                    id.setProductId(product.getId());
                    id.setCategoryId(category.categoryId());

                    ProductCategoryMapping mapping = new ProductCategoryMapping();
                    mapping.setId(id);
                    mapping.setCategoryName(category.categoryName());
                    mapping.setCategoryNameEn(category.categoryNameEn());
                    mapping.setPrimary(Boolean.TRUE.equals(category.isPrimary()));
                    return mapping;
                })
                .toList();
        productCategoryMappingRepository.saveAll(mappings);
    }

    private Map<Long, Category> findCategoriesById(List<ProductCategoryMapping> mappings) {
        Set<Long> categoryIds = mappings.stream()
                .map(mapping -> mapping.getId().getCategoryId())
                .collect(Collectors.toSet());
        return categoryRepository.findAllById(categoryIds).stream()
                .collect(Collectors.toMap(Category::getId, Function.identity()));
    }
}
