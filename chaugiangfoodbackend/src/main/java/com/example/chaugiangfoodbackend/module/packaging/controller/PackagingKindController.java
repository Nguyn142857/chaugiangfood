package com.example.chaugiangfoodbackend.module.packaging.controller;

import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingKindRequest;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingKindResponse;
import com.example.chaugiangfoodbackend.module.packaging.service.PackagingKindService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Loại vỏ: GET /api/packaging-kinds công khai (trang sản phẩm ghép tên bao bì + đơn vị theo ngôn ngữ),
 * thêm / sửa / xóa ở /api/admin/packaging-kinds (yêu cầu đăng nhập admin, xem SecurityConfig).
 */
@RestController
public class PackagingKindController {
    private final PackagingKindService service;

    public PackagingKindController(PackagingKindService service) {
        this.service = service;
    }

    @GetMapping({"/api/packaging-kinds", "/api/admin/packaging-kinds"})
    public List<PackagingKindResponse> list() {
        return service.list();
    }

    @PostMapping("/api/admin/packaging-kinds")
    @ResponseStatus(HttpStatus.CREATED)
    public PackagingKindResponse create(@Valid @RequestBody PackagingKindRequest request) {
        return service.create(request);
    }

    @PutMapping("/api/admin/packaging-kinds/{id}")
    public PackagingKindResponse update(@PathVariable Long id, @Valid @RequestBody PackagingKindRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/api/admin/packaging-kinds/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        service.delete(id);
    }
}
