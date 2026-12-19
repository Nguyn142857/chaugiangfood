package com.example.chaugiangfoodbackend.module.news.dto;

import com.example.chaugiangfoodbackend.entity.NewsCategory;

/** Danh mục tin công khai kèm số bài đã xuất bản, dùng cho thanh lọc trang Tin tức. */
public record NewsCategoryResponse(Long id, String name, String nameEn, String nameZh,
                                   String slug, int sortOrder, long articleCount) {
    public static NewsCategoryResponse from(NewsCategory category, long articleCount) {
        return new NewsCategoryResponse(category.getId(), category.getName(), category.getNameEn(),
                category.getNameZh(), category.getSlug(),
                category.getSortOrder() == null ? 0 : category.getSortOrder(), articleCount);
    }
}
