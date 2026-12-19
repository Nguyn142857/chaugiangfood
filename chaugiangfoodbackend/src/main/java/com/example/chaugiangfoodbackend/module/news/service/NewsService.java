package com.example.chaugiangfoodbackend.module.news.service;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsStatus;
import com.example.chaugiangfoodbackend.module.news.dto.NewsCategoryResponse;
import com.example.chaugiangfoodbackend.repository.NewsCategoryRepository;
import com.example.chaugiangfoodbackend.repository.NewsRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class NewsService {
    private final NewsRepository newsRepository;
    private final NewsCategoryRepository newsCategoryRepository;

    public NewsService(NewsRepository newsRepository, NewsCategoryRepository newsCategoryRepository) {
        this.newsRepository = newsRepository;
        this.newsCategoryRepository = newsCategoryRepository;
    }

    /**
     * Bài đã xuất bản, lọc tùy chọn theo loại (type) và slug danh mục tin (categorySlug).
     * Slug danh mục không tồn tại hoặc đã ẩn trả về trang rỗng.
     */
    @Transactional(readOnly = true)
    public Page<News> getPublished(String type, String categorySlug, Pageable pageable) {
        if (type != null && type.isBlank()) type = null;
        Long categoryId = null;
        if (categorySlug != null && !categorySlug.isBlank()) {
            var category = newsCategoryRepository.findBySlugAndActiveTrue(categorySlug.trim());
            if (category.isEmpty()) {
                return Page.empty(pageable);
            }
            categoryId = category.get().getId();
        }
        return newsRepository.findPublished(NewsStatus.PUBLISHED, type, categoryId, pageable);
    }

    /** Danh mục tin đang bật, theo thứ tự sắp xếp, kèm số bài đã xuất bản của mỗi danh mục. */
    @Transactional(readOnly = true)
    public List<NewsCategoryResponse> getCategories() {
        Map<Long, Long> counts = new HashMap<>();
        for (Object[] row : newsRepository.countPublishedByCategory(NewsStatus.PUBLISHED)) {
            counts.put((Long) row[0], (Long) row[1]);
        }
        return newsCategoryRepository.findByActiveTrueOrderBySortOrderAscIdAsc().stream()
                .map(category -> NewsCategoryResponse.from(category, counts.getOrDefault(category.getId(), 0L)))
                .toList();
    }

    @Transactional(readOnly = true)
    public News getPublishedBySlug(String slug) {
        return newsRepository.findBySlugAndStatusAndDeletedAtIsNull(slug, NewsStatus.PUBLISHED)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "News article not found"));
    }
}
