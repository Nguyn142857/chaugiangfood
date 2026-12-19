package com.example.chaugiangfoodbackend.module.productspec.controller;

import com.example.chaugiangfoodbackend.module.productspec.dto.ProductionModelRequest;
import com.example.chaugiangfoodbackend.module.productspec.dto.ProductionModelResponse;
import com.example.chaugiangfoodbackend.module.productspec.dto.ShelfLifeOptionRequest;
import com.example.chaugiangfoodbackend.module.productspec.dto.ShelfLifeOptionResponse;
import com.example.chaugiangfoodbackend.module.productspec.service.ProductionModelService;
import com.example.chaugiangfoodbackend.module.productspec.service.ShelfLifeOptionService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Các lựa chọn trong bảng thông số sản phẩm: nguyên liệu (OEM / ODM ...) và mốc hạn sử dụng.
 * GET /api/production-models công khai (trang sản phẩm hiện tên theo ngôn ngữ);
 * còn lại ở /api/admin/... (yêu cầu đăng nhập admin, xem SecurityConfig).
 */
@RestController
public class ProductSpecOptionController {
    private final ProductionModelService productionModelService;
    private final ShelfLifeOptionService shelfLifeOptionService;

    public ProductSpecOptionController(ProductionModelService productionModelService,
                                       ShelfLifeOptionService shelfLifeOptionService) {
        this.productionModelService = productionModelService;
        this.shelfLifeOptionService = shelfLifeOptionService;
    }

    @GetMapping({"/api/production-models", "/api/admin/production-models"})
    public List<ProductionModelResponse> listProductionModels() {
        return productionModelService.list();
    }

    @PostMapping("/api/admin/production-models")
    @ResponseStatus(HttpStatus.CREATED)
    public ProductionModelResponse createProductionModel(@Valid @RequestBody ProductionModelRequest request) {
        return productionModelService.create(request);
    }

    @PutMapping("/api/admin/production-models/{id}")
    public ProductionModelResponse updateProductionModel(@PathVariable Long id,
                                                         @Valid @RequestBody ProductionModelRequest request) {
        return productionModelService.update(id, request);
    }

    @DeleteMapping("/api/admin/production-models/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteProductionModel(@PathVariable Long id) {
        productionModelService.delete(id);
    }

    @GetMapping("/api/admin/shelf-life-options")
    public List<ShelfLifeOptionResponse> listShelfLifeOptions() {
        return shelfLifeOptionService.list();
    }

    @PostMapping("/api/admin/shelf-life-options")
    @ResponseStatus(HttpStatus.CREATED)
    public ShelfLifeOptionResponse createShelfLifeOption(@Valid @RequestBody ShelfLifeOptionRequest request) {
        return shelfLifeOptionService.create(request);
    }

    @PutMapping("/api/admin/shelf-life-options/{id}")
    public ShelfLifeOptionResponse updateShelfLifeOption(@PathVariable Long id,
                                                         @Valid @RequestBody ShelfLifeOptionRequest request) {
        return shelfLifeOptionService.update(id, request);
    }

    @DeleteMapping("/api/admin/shelf-life-options/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteShelfLifeOption(@PathVariable Long id) {
        shelfLifeOptionService.delete(id);
    }
}
