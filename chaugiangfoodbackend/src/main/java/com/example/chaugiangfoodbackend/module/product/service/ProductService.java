package com.example.chaugiangfoodbackend.module.product.service;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Category;
import com.example.chaugiangfoodbackend.entity.CompanyCertification;
import com.example.chaugiangfoodbackend.entity.ProductCertificateLink;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMappingId;
import com.example.chaugiangfoodbackend.entity.ProductCertification;
import com.example.chaugiangfoodbackend.entity.ProductImage;
import com.example.chaugiangfoodbackend.entity.Products;
import com.example.chaugiangfoodbackend.common.PageResponse;
import com.example.chaugiangfoodbackend.module.product.dto.ProductCategoryRequest;
import com.example.chaugiangfoodbackend.module.product.dto.ProductCertificationCodes;
import com.example.chaugiangfoodbackend.module.product.dto.ProductResponse;
import com.example.chaugiangfoodbackend.module.product.dto.ProductRequest;
import com.example.chaugiangfoodbackend.repository.CategoryRepository;
import com.example.chaugiangfoodbackend.repository.ProductCategoryMappingRepository;
import com.example.chaugiangfoodbackend.repository.ProductCertificationRepository;
import com.example.chaugiangfoodbackend.repository.CompanyCertificationRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import com.example.chaugiangfoodbackend.repository.ProductImageRepository;
import com.example.chaugiangfoodbackend.repository.ProductCertificateLinkRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashSet;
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
    private final ProductCertificateLinkRepository certificateLinkRepository;
    private final ProductSpecCatalog specCatalog;

    public ProductService(
            ProductsRepository productsRepository,
            ProductCategoryMappingRepository productCategoryMappingRepository,
            CategoryRepository categoryRepository,
            ProductCertificationRepository productCertificationRepository,
            CompanyCertificationRepository companyCertificationRepository,
            ProductImageRepository productImageRepository,
            ProductCertificateLinkRepository certificateLinkRepository,
            ProductSpecCatalog specCatalog
    ) {
        this.productsRepository = productsRepository;
        this.productCategoryMappingRepository = productCategoryMappingRepository;
        this.categoryRepository = categoryRepository;
        this.productCertificationRepository = productCertificationRepository;
        this.companyCertificationRepository = companyCertificationRepository;
        this.productImageRepository = productImageRepository;
        this.certificateLinkRepository = certificateLinkRepository;
        this.specCatalog = specCatalog;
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
                selectedCertifications(
                        certificateLinkRepository.findAllByProductIdOrderBySortOrderAscIdAsc(product.getId()),
                        null),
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
        Map<Long, List<ProductCertificateLink>> linksByProduct = productIds.isEmpty()
                ? Map.of()
                : certificateLinkRepository.findAllByProductIdInOrderBySortOrderAscIdAsc(productIds).stream()
                        .collect(Collectors.groupingBy(ProductCertificateLink::getProductId));
        Map<Long, CompanyCertification> libraryById = certificationsById(linksByProduct.values().stream()
                .flatMap(List::stream)
                .map(ProductCertificateLink::getCompanyCertificationId)
                .collect(Collectors.toSet()));
        return PageResponse.from(products, product ->
                ProductResponse.from(
                        product,
                        mappingsByProduct.getOrDefault(product.getId(), List.of()),
                        categoriesById,
                        certificationsByProduct.getOrDefault(product.getId(), List.of()),
                        selectedCertifications(linksByProduct.getOrDefault(product.getId(), List.of()), libraryById),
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
        replaceSafetyCertificate(savedProduct, request.safetyCertificate(), request.safetyCertificateImageUrls());
        replaceCertificationLinks(savedProduct, request.certificationIds());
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
        replaceSafetyCertificate(savedProduct, request.safetyCertificate(), request.safetyCertificateImageUrls());
        replaceCertificationLinks(savedProduct, request.certificationIds());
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
        product.setNameZh(request.nameZh());
        product.setSlug(request.slug());
        product.setShortDescription(request.shortDescription());
        product.setShortDescriptionEn(request.shortDescriptionEn());
        product.setShortDescriptionZh(request.shortDescriptionZh());
        product.setDescription(request.description());
        product.setDescriptionEn(request.descriptionEn());
        product.setDescriptionZh(request.descriptionZh());
        Integer volumeMl = resolveVolumeMl(request.volumeMl(), request.volume());
        requirePositive(volumeMl, "Volume must be greater than zero");
        product.setVolumeMl(volumeMl);
        product.setPackingSpecification(request.packingSpecification());
        product.setPackingSpecificationEn(request.packingSpecificationEn());
        product.setPackingSpecificationZh(request.packingSpecificationZh());
        product.setSellingPoints(request.sellingPoints());
        product.setSellingPointsEn(request.sellingPointsEn());
        product.setSellingPointsZh(request.sellingPointsZh());
        String packagingType = blankToNull(request.packagingType());
        if (packagingType != null && !specCatalog.hasPackagingType(packagingType)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unknown packaging type: " + packagingType);
        }
        product.setPackagingType(packagingType);
        String productionModel = blankToNull(request.productionModel());
        if (productionModel != null && !specCatalog.hasProductionModel(productionModel)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unknown production model: " + productionModel);
        }
        product.setProductionModel(productionModel);
        if (request.shelfLifeMonths() != null && !specCatalog.hasShelfLife(request.shelfLifeMonths())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Shelf life " + request.shelfLifeMonths() + " months is not in the shelf life list");
        }
        product.setShelfLifeMonths(request.shelfLifeMonths());
        Integer moqQuantity = resolveInteger(request.moqQuantity(), request.moq());
        requirePositive(moqQuantity, "MOQ quantity must be greater than zero");
        product.setMoqQuantity(moqQuantity);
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

    /**
     * Ghi lại "Chứng nhận an toàn" của sản phẩm: phần chữ (mã SAFETY) và các ảnh (mã SAFETY_IMG_n).
     * Có thể chỉ có chữ, chỉ có ảnh, hoặc cả hai.
     */
    private void replaceSafetyCertificate(Products product, String safetyCertificate, List<String> imageUrls) {
        productCertificationRepository.deleteAll(
                productCertificationRepository.findAllByProductId(product.getId())
                        .stream()
                        .filter(certification -> ProductCertificationCodes.isSafety(certification.getCertCode()))
                        .toList()
        );
        productCertificationRepository.flush();

        String text = safetyCertificate == null ? "" : safetyCertificate.trim();
        if (!text.isEmpty()) {
            ProductCertification certification = new ProductCertification();
            certification.setProductId(product.getId());
            certification.setCertCode(ProductCertificationCodes.SAFETY);
            certification.setCertName(text);
            productCertificationRepository.save(certification);
        }

        if (imageUrls == null) return;
        // cert_name bắt buộc có giá trị: dùng phần chữ nếu có, không thì một nhãn chung
        String imageName = text.isEmpty() ? "Safety certificate" : text;
        int order = 1;
        for (String imageUrl : imageUrls) {
            if (imageUrl == null || imageUrl.isBlank()) continue;
            ProductCertification image = new ProductCertification();
            image.setProductId(product.getId());
            image.setCertCode(ProductCertificationCodes.safetyImage(order++));
            image.setCertName(imageName);
            image.setCertificateUrl(imageUrl.trim());
            productCertificationRepository.save(image);
        }
    }

    /**
     * Ghi lại các chứng nhận sản phẩm chọn từ thư viện, giữ đúng thứ tự admin chọn.
     * null = không gửi lên → giữ nguyên lựa chọn cũ.
     */
    private void replaceCertificationLinks(Products product, List<Long> certificationIds) {
        if (certificationIds == null) return;

        List<Long> ids = new ArrayList<>(new LinkedHashSet<>(certificationIds));
        if (companyCertificationRepository.findAllById(ids).size() != ids.size()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Certification not found");
        }

        certificateLinkRepository.deleteAll(
                certificateLinkRepository.findAllByProductIdOrderBySortOrderAscIdAsc(product.getId()));
        certificateLinkRepository.flush();

        int sortOrder = 1;
        for (Long id : ids) {
            ProductCertificateLink link = new ProductCertificateLink();
            link.setProductId(product.getId());
            link.setCompanyCertificationId(id);
            link.setSortOrder(sortOrder++);
            certificateLinkRepository.save(link);
        }
    }

    /** Chứng nhận thư viện theo đúng thứ tự liên kết; libraryById = null thì tự tải. */
    private List<CompanyCertification> selectedCertifications(
            List<ProductCertificateLink> links, Map<Long, CompanyCertification> libraryById) {
        if (links.isEmpty()) return List.of();
        Map<Long, CompanyCertification> library = libraryById != null
                ? libraryById
                : certificationsById(links.stream()
                        .map(ProductCertificateLink::getCompanyCertificationId)
                        .collect(Collectors.toSet()));
        return links.stream()
                .map(link -> library.get(link.getCompanyCertificationId()))
                .filter(java.util.Objects::nonNull)
                .toList();
    }

    private Map<Long, CompanyCertification> certificationsById(Set<Long> ids) {
        if (ids.isEmpty()) return Map.of();
        return companyCertificationRepository.findAllById(ids).stream()
                .collect(Collectors.toMap(CompanyCertification::getId, Function.identity()));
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
        return resolveInteger(value, legacyValue);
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

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    private void requirePositive(Integer value, String message) {
        if (value != null && value <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, message);
        }
    }

    private Map<Long, Category> findCategoriesById(List<ProductCategoryMapping> mappings) {
        Set<Long> categoryIds = mappings.stream()
                .map(mapping -> mapping.getId().getCategoryId())
                .collect(Collectors.toSet());
        return categoryRepository.findAllById(categoryIds).stream()
                .collect(Collectors.toMap(category -> category.getId(), Function.identity()));
    }
}
