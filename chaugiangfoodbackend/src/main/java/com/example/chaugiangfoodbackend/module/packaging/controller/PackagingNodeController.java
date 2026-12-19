package com.example.chaugiangfoodbackend.module.packaging.controller;

import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingNodeRequest;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingNodeResponse;
import com.example.chaugiangfoodbackend.module.packaging.service.PackagingNodeService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Chất liệu và kiểu bao bì: GET công khai (trang sản phẩm ghép tên theo ngôn ngữ),
 * thêm / sửa / xóa ở /api/admin/... (yêu cầu đăng nhập admin, xem SecurityConfig).
 */
@RestController
public class PackagingNodeController {
    private final PackagingNodeService service;

    public PackagingNodeController(PackagingNodeService service) {
        this.service = service;
    }

    @GetMapping({"/api/packaging-materials", "/api/admin/packaging-materials"})
    public List<PackagingNodeResponse> listMaterials() {
        return service.listMaterials();
    }

    @PostMapping("/api/admin/packaging-materials")
    @ResponseStatus(HttpStatus.CREATED)
    public PackagingNodeResponse createMaterial(@Valid @RequestBody PackagingNodeRequest request) {
        return service.createMaterial(request);
    }

    @PutMapping("/api/admin/packaging-materials/{id}")
    public PackagingNodeResponse updateMaterial(@PathVariable Long id, @Valid @RequestBody PackagingNodeRequest request) {
        return service.updateMaterial(id, request);
    }

    @DeleteMapping("/api/admin/packaging-materials/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteMaterial(@PathVariable Long id) {
        service.deleteMaterial(id);
    }

    @GetMapping({"/api/packaging-styles", "/api/admin/packaging-styles"})
    public List<PackagingNodeResponse> listStyles() {
        return service.listStyles();
    }

    @PostMapping("/api/admin/packaging-styles")
    @ResponseStatus(HttpStatus.CREATED)
    public PackagingNodeResponse createStyle(@Valid @RequestBody PackagingNodeRequest request) {
        return service.createStyle(request);
    }

    @PutMapping("/api/admin/packaging-styles/{id}")
    public PackagingNodeResponse updateStyle(@PathVariable Long id, @Valid @RequestBody PackagingNodeRequest request) {
        return service.updateStyle(id, request);
    }

    @DeleteMapping("/api/admin/packaging-styles/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteStyle(@PathVariable Long id) {
        service.deleteStyle(id);
    }
}
