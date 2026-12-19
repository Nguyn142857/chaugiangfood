package com.example.chaugiangfoodbackend.module.newstype.controller;

import com.example.chaugiangfoodbackend.module.newstype.dto.NewsContentTypeRequest;
import com.example.chaugiangfoodbackend.module.newstype.dto.NewsContentTypeResponse;
import com.example.chaugiangfoodbackend.module.newstype.service.NewsContentTypeService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Loại nội dung bài viết: GET /api/news-content-types công khai (trang tin tức cần tên + đường dẫn),
 * thêm / sửa / xóa ở /api/admin/news-content-types (yêu cầu đăng nhập admin, xem SecurityConfig).
 */
@RestController
public class NewsContentTypeController {
    private final NewsContentTypeService service;

    public NewsContentTypeController(NewsContentTypeService service) {
        this.service = service;
    }

    @GetMapping({"/api/news-content-types", "/api/admin/news-content-types"})
    public List<NewsContentTypeResponse> list() {
        return service.list();
    }

    @PostMapping("/api/admin/news-content-types")
    @ResponseStatus(HttpStatus.CREATED)
    public NewsContentTypeResponse create(@Valid @RequestBody NewsContentTypeRequest request) {
        return service.create(request);
    }

    @PutMapping("/api/admin/news-content-types/{id}")
    public NewsContentTypeResponse update(@PathVariable Long id, @Valid @RequestBody NewsContentTypeRequest request) {
        return service.update(id, request);
    }

    @DeleteMapping("/api/admin/news-content-types/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        service.delete(id);
    }
}
