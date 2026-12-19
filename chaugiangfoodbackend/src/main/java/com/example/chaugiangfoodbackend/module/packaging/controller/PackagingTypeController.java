package com.example.chaugiangfoodbackend.module.packaging.controller;

import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingTypeRequest;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingTypeResponse;
import com.example.chaugiangfoodbackend.module.packaging.service.PackagingTypeService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Loại lon / chai: GET /api/packaging-types công khai (trang sản phẩm cần để hiện quy cách),
 * thêm / sửa / xóa ở /api/admin/packaging-types (yêu cầu đăng nhập admin, xem SecurityConfig).
 */
@RestController
public class PackagingTypeController {
    private final PackagingTypeService packagingTypeService;

    public PackagingTypeController(PackagingTypeService packagingTypeService) {
        this.packagingTypeService = packagingTypeService;
    }

    @GetMapping({"/api/packaging-types", "/api/admin/packaging-types"})
    public List<PackagingTypeResponse> list() {
        return packagingTypeService.list();
    }

    @PostMapping("/api/admin/packaging-types")
    @ResponseStatus(HttpStatus.CREATED)
    public PackagingTypeResponse create(@Valid @RequestBody PackagingTypeRequest request) {
        return packagingTypeService.create(request);
    }

    @PutMapping("/api/admin/packaging-types/{id}")
    public PackagingTypeResponse update(@PathVariable Long id, @Valid @RequestBody PackagingTypeRequest request) {
        return packagingTypeService.update(id, request);
    }

    @DeleteMapping("/api/admin/packaging-types/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        packagingTypeService.delete(id);
    }
}
