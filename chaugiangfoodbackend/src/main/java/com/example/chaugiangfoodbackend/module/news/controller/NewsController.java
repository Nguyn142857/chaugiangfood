package com.example.chaugiangfoodbackend.module.news.controller;

import com.example.chaugiangfoodbackend.common.PageResponse;
import com.example.chaugiangfoodbackend.module.news.dto.NewsCategoryResponse;
import com.example.chaugiangfoodbackend.module.news.dto.NewsResponse;
import com.example.chaugiangfoodbackend.module.news.service.NewsService;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/news")
public class NewsController {
    private final NewsService newsService;

    public NewsController(NewsService newsService) {
        this.newsService = newsService;
    }

    /**
     * Danh sách bài đã xuất bản, mới nhất trước.
     * type (mã loại nội dung, VD NEWS / EVENT) và category (slug danh mục tin) đều không bắt buộc; bỏ trống là lấy tất cả.
     */
    @GetMapping
    public PageResponse<NewsResponse> getNews(
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String category,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        validatePage(page, size);
        var result = newsService.getPublished(type, category,
                PageRequest.of(page, size, org.springframework.data.domain.Sort.by("publishedAt").descending()));
        return PageResponse.from(result, NewsResponse::from);
    }

    /** Danh mục tin đang bật kèm số bài, cho thanh lọc trang Tin tức. */
    @GetMapping("/categories")
    public List<NewsCategoryResponse> getCategories() {
        return newsService.getCategories();
    }

    @GetMapping("/{slug}")
    public NewsResponse getNewsBySlug(@PathVariable String slug) {
        return NewsResponse.from(newsService.getPublishedBySlug(slug));
    }

    private void validatePage(int page, int size) {
        if (page < 0 || size < 1 || size > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid page or size");
        }
    }
}
