package com.example.chaugiangfoodbackend.module.news.controller;

import com.example.chaugiangfoodbackend.common.PageResponse;
import com.example.chaugiangfoodbackend.entity.NewsEventType;
import com.example.chaugiangfoodbackend.module.news.dto.NewsResponse;
import com.example.chaugiangfoodbackend.module.news.service.NewsService;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/news")
public class NewsController {
    private final NewsService newsService;

    public NewsController(NewsService newsService) {
        this.newsService = newsService;
    }

    @GetMapping
    public PageResponse<NewsResponse> getNews(
            @RequestParam(defaultValue = "NEWS") NewsEventType type,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        validatePage(page, size);
        var result = newsService.getPublished(type,
                PageRequest.of(page, size, org.springframework.data.domain.Sort.by("publishedAt").descending()));
        return PageResponse.from(result, NewsResponse::from);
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
