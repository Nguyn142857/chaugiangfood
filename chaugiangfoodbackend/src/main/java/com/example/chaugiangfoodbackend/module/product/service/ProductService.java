package com.example.chaugiangfoodbackend.module.product.service;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMappingId;
import com.example.chaugiangfoodbackend.entity.ProductCertification;
import com.example.chaugiangfoodbackend.entity.ProductImage;
import com.example.chaugiangfoodbackend.entity.Products;
import com.example.chaugiangfoodbackend.common.PageResponse;
import com.example.chaugiangfoodbackend.module.product.dto.ProductCategoryRequest;
import com.example.chaugiangfoodbackend.module.product.dto.ProductResponse;
import com.example.chaugiangfoodbackend.module.product.dto.ProductRequest;
import com.example.chaugiangfoodbackend.repository.CategoryRepository;
import com.example.chaugiangfoodbackend.repository.ProductCategoryMappingRepository;
import com.example.chaugiangfoodbackend.repository.ProductCertificationRepository;
import com.example.chaugiangfoodbackend.repository.CompanyCertificationRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import com.example.chaugiangfoodbackend.repository.ProductImageRepository;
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
    private final ProductCertificationRepository productCertificationRepository;
    private final CompanyCertificationRepository companyCertificationRepository;
    private final ProductImageRepository productImageRepository;

    public ProductService(
            ProductsRepository productsRepository,
            ProductCategoryMappingRepository productCategoryMappingRepository,
            CategoryRepository categoryRepository,
            ProductCertificationRepository productCertificationRepository,
            CompanyCertificationRepository companyCertificationRepository,
            ProductImageRepository productImageRepository
    ) {
        this.productsRepository = productsRepository;
        this.productCategoryMappingRepository = productCategoryMappingRepository;
        this.categoryRepository = categoryRepository;
        this.productCertificationRepository = productCertificationRepository;
        this.companyCertificationRepository = companyCertificationRepository;
        this.productImageRepository = productImageRepository;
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
        return ProductResponse.from(
                product,
                mappings,
                findCategoriesById(mappings),
                productCertificationRepository.findAllByProductId(product.getId()),
                companyCertificationRepository.findAllByOrderByCertNameAsc(),
                additionalImageUrls(product.getId())
        );
    }

    @Transactional(readOnly = true)
    public PageResponse<ProductResponse> toResponsePage(Page<Products> products) {
        List<Long> productIds = products.getContent().stream().map(product -> product.getId()).toList();
        List<ProductCategoryMapping> mappings = productIds.isEmpty()
                ? List.of()
                : productCategoryMappingRepository.findAllById_ProductIdIn(productIds);
        Map<Long, List<ProductCategoryMapping>> mappingsByProduct = mappings.stream()
                .collect(Collectors.groupingBy(mapping -> mapping.getId().getProductId()));
        Map<Long, Category> categoriesById = findCategoriesById(mappings);
        Map<Long, List<ProductCertification>> certificationsByProduct =
                productCertificationRepository.findAllByProductIdIn(productIds).stream()
                        .collect(Collectors.groupingBy(certification -> certification.getProductId()));
        Map<Long, List<String>> additionalImagesByProduct = productIds.isEmpty()
                ? Map.of()
                : productImageRepository.findAllByProductIdIn(productIds).stream()
                        .filter(image -> !Boolean.TRUE.equals(image.getPrimary()))
                        .collect(Collectors.groupingBy(ProductImage::getProductId,
                                Collectors.mapping(ProductImage::getImageUrl, Collectors.toList())));
        return PageResponse.from(products, product ->
                ProductResponse.from(
                        product,
                        mappingsByProduct.getOrDefault(product.getId(), List.of()),
                        categoriesById,
                        certificationsByProduct.getOrDefault(product.getId(), List.of()),
                        companyCertificationRepository.findAllByOrderByCertNameAsc(),
                        additionalImagesByProduct.getOrDefault(product.getId(), List.of())
                )
        );
    }

    @Transactional
    public Products create(ProductRequest request) {
        if (productsRepository.existsBySku(request.sku())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "SKU already exists");
        }
        Products product = new Products();
        apply(product, request);
        product.setSlug(createUniqueSlug(request.slug(), null));
        Products savedProduct = productsRepository.save(product);
        replaceCategories(savedProduct, request.categories());
        replaceSafetyCertificate(savedProduct, request.safetyCertificate());
        replaceImages(savedProduct, request.thumbnailUrl(), request.additionalImageUrls());
        return savedProduct;
    }

    @Transactional
    public Products update(Long id, ProductRequest request) {
        Products product = getById(id);
        if (productsRepository.existsBySkuAndIdNot(request.sku(), id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "SKU already exists");
        }
        apply(product, request);
        product.setSlug(createUniqueSlug(request.slug(), id));
        Products savedProduct = productsRepository.save(product);
        replaceCategories(savedProduct, request.categories());
        replaceSafetyCertificate(savedProduct, request.safetyCertificate());
        replaceImages(savedProduct, request.thumbnailUrl(), request.additionalImageUrls());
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
        product.setManufacturer(request.manufacturer());
        product.setRawMaterials(request.rawMaterials());
        product.setRawMaterialsEn(request.rawMaterialsEn());
        product.setVolumeMl(resolveVolumeMl(request.volumeMl(), request.volume()));
        product.setPackingSpecification(request.packingSpecification());
        product.setPackingSpecificationEn(request.packingSpecificationEn());
        product.setPlaceOfOrigin(request.placeOfOrigin());
        product.setPlaceOfOriginEn(request.placeOfOriginEn());
        Integer shelfLifeMonths = resolveInteger(request.shelfLifeMonths(), request.shelfLife());
        product.setShelfLifeMonths(shelfLifeMonths == null ? null : shelfLifeMonths.shortValue());
        product.setSalesLocations(request.salesLocations());
        product.setSalesLocationsEn(request.salesLocationsEn());
        product.setSellingPoints(request.sellingPoints());
        product.setSellingPointsEn(request.sellingPointsEn());
        product.setPaymentTerms(request.paymentTerms());
        product.setMoqQuantity(resolveInteger(request.moqQuantity(), request.moq()));
        product.setMoqUnit(request.moqUnit());
        product.setThumbnailUrl(request.thumbnailUrl());
        product.setIsFeatured(request.isFeatured());
        product.setStatus(request.status());
    }

    private String createUniqueSlug(String requestedSlug, Long excludedId) {
        String baseSlug = toSlug(requestedSlug);
        if (baseSlug.isBlank()) {
            baseSlug = "san-pham";
        }

        String candidate = baseSlug;
        int suffix = 2;
        while (excludedId == null
                ? productsRepository.existsBySlug(candidate)
                : productsRepository.existsBySlugAndIdNot(candidate, excludedId)) {
            candidate = baseSlug + "-" + suffix++;
        }
        return candidate;
    }

    private String toSlug(String value) {
        if (value == null) return "";
        String normalized = java.text.Normalizer.normalize(value, java.text.Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd')
                .replace('Đ', 'D')
                .toLowerCase(java.util.Locale.ROOT);
        return normalized.replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-+|-+$", "");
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
        productCategoryMappingRepository.flush();

        List<ProductCategoryMapping> mappings = categories.stream()
                .map(category -> {
                    ProductCategoryMappingId id = new ProductCategoryMappingId();
                    id.setProductId(product.getId());
                    id.setCategoryId(category.categoryId());

                    ProductCategoryMapping mapping = new ProductCategoryMapping();
                    mapping.setId(id);
                    mapping.setPrimary(Boolean.TRUE.equals(category.isPrimary()));
                    return mapping;
                })
                .toList();
        productCategoryMappingRepository.saveAll(mappings);
    }

    private void replaceSafetyCertificate(Products product, String safetyCertificate) {
        productCertificationRepository.deleteAll(
                productCertificationRepository.findAllByProductId(product.getId())
                        .stream()
                        .filter(certification -> "SAFETY".equals(certification.getCertCode()))
                        .toList()
        );
        productCertificationRepository.flush();

        if (safetyCertificate == null || safetyCertificate.isBlank()) return;

        ProductCertification certification = new ProductCertification();
        certification.setProductId(product.getId());
        certification.setCertCode("SAFETY");
        certification.setCertName(safetyCertificate.trim());
        productCertificationRepository.save(certification);
    }

    private void replaceImages(Products product, String thumbnailUrl, List<String> additionalImageUrls) {
        productImageRepository.deleteAll(
                productImageRepository.findAllByProductIdOrderBySortOrderAscIdAsc(product.getId())
        );
        productImageRepository.flush();

        int sortOrder = 1;
        if (thumbnailUrl != null && !thumbnailUrl.isBlank()) {
            ProductImage primary = new ProductImage();
            primary.setProductId(product.getId());
            primary.setImageUrl(thumbnailUrl.trim());
            primary.setAltText(product.getName());
            primary.setSortOrder(sortOrder++);
            primary.setPrimary(true);
            productImageRepository.save(primary);
        }

        if (additionalImageUrls != null) {
            for (String imageUrl : additionalImageUrls) {
                if (imageUrl == null || imageUrl.isBlank()) continue;
                ProductImage image = new ProductImage();
                image.setProductId(product.getId());
                image.setImageUrl(imageUrl.trim());
                image.setAltText(product.getName());
                image.setSortOrder(sortOrder++);
                image.setPrimary(false);
                productImageRepository.save(image);
            }
        }
    }

    private List<String> additionalImageUrls(Long productId) {
        return productImageRepository.findAllByProductIdOrderBySortOrderAscIdAsc(productId).stream()
                .filter(image -> !Boolean.TRUE.equals(image.getPrimary()))
                .map(ProductImage::getImageUrl)
                .filter(url -> url != null && !url.isBlank())
                .toList();
    }

    private Integer resolveVolumeMl(Integer value, String legacyValue) {
        if (value != null) return value;
        return parseLeadingInteger(legacyValue);
    }

    private Integer resolveInteger(Integer value, String legacyValue) {
        if (value != null) return value;
        return parseLeadingInteger(legacyValue);
    }

    private Integer parseLeadingInteger(String value) {
        if (value == null || value.isBlank()) return null;
        var matcher = java.util.regex.Pattern.compile("\\d+").matcher(value);
        return matcher.find() ? Integer.valueOf(matcher.group()) : null;
    }

    private Map<Long, Category> findCategoriesById(List<ProductCategoryMapping> mappings) {
        Set<Long> categoryIds = mappings.stream()
                .map(mapping -> mapping.getId().getCategoryId())
                .collect(Collectors.toSet());
        return categoryRepository.findAllById(categoryIds).stream()
                .collect(Collectors.toMap(category -> category.getId(), Function.identity()));
    }
}
