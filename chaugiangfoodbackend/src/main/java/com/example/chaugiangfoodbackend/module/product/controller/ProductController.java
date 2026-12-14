package com.example.chaugiangfoodbackend.module.product.controller;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.common.PageResponse;
import com.example.chaugiangfoodbackend.module.product.dto.ProductRequest;
import com.example.chaugiangfoodbackend.module.product.dto.ProductResponse;
import com.example.chaugiangfoodbackend.module.product.service.ProductService;
import jakarta.validation.Valid;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/products")
public class ProductController {
    private final ProductService productService;

    public ProductController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping
    public PageResponse<ProductResponse> getProducts(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) ProductStatus status,
            @RequestParam(required = false) Boolean featured,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size,
            @RequestParam(defaultValue = "DESC") Sort.Direction direction,
            Authentication authentication) {
        if (page < 0 || size < 1 || size > 100) {
            throw new org.springframework.web.server.ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "Page must be non-negative and size must be between 1 and 100");
        }
        ProductStatus visibleStatus = canManage(authentication) ? status : ProductStatus.ACTIVE;
        var result = productService.search(keyword, visibleStatus, featured, categoryId,
                PageRequest.of(page, size, Sort.by(direction, "createdAt")));
        return productService.toResponsePage(result);
    }

    @GetMapping("/{id}")
    public ProductResponse getProduct(@PathVariable Long id, Authentication authentication) {
        var product = productService.getById(id);
        if (!canManage(authentication) && product.getStatus() != ProductStatus.ACTIVE) {
            throw new org.springframework.web.server.ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found");
        }
        return productService.toResponse(product);
    }

    @GetMapping("/slug/{slug}")
    public ProductResponse getProductBySlug(@PathVariable String slug, Authentication authentication) {
        var product = productService.getBySlug(slug);
        if (!canManage(authentication) && product.getStatus() != ProductStatus.ACTIVE) {
            throw new org.springframework.web.server.ResponseStatusException(HttpStatus.NOT_FOUND, "Product not found");
        }
        return productService.toResponse(product);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductResponse createProduct(@Valid @RequestBody ProductRequest request) {
        return productService.toResponse(productService.create(request));
    }

    @PutMapping("/{id}")
    public ProductResponse updateProduct(@PathVariable Long id, @Valid @RequestBody ProductRequest request) {
        return productService.toResponse(productService.update(id, request));
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteProduct(@PathVariable Long id) {
        productService.softDelete(id);
    }

    private boolean canManage(Authentication authentication) {
        return authentication != null && authentication.getAuthorities().stream()
                .anyMatch(authority -> authority.getAuthority().equals("ROLE_SUPER_ADMIN")
                        || authority.getAuthority().equals("ROLE_ADMIN")
                        || authority.getAuthority().equals("ROLE_EDITOR"));
    }
}
