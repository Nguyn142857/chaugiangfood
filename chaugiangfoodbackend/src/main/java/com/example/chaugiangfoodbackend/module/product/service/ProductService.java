package com.example.chaugiangfoodbackend.module.product.service;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Products;
import com.example.chaugiangfoodbackend.module.product.dto.ProductRequest;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;

@Service
public class ProductService {
    private final ProductsRepository productsRepository;

    public ProductService(ProductsRepository productsRepository) {
        this.productsRepository = productsRepository;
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
        return productsRepository.save(product);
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
        return productsRepository.save(product);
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
}
