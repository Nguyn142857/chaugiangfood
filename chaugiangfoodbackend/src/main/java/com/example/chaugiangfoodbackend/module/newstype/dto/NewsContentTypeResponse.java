package com.example.chaugiangfoodbackend.module.newstype.dto;

import com.example.chaugiangfoodbackend.entity.NewsContentType;

public record NewsContentTypeResponse(
        Long id,
        String code,
        String urlSlug,
        String name,
        String nameEn,
        String nameZh,
        Integer sortOrder,
        long articleCount
) {
    public static NewsContentTypeResponse from(NewsContentType type, long articleCount) {
        return new NewsContentTypeResponse(type.getId(), type.getCode(), type.getUrlSlug(), type.getName(),
                type.getNameEn(), type.getNameZh(), type.getSortOrder(), articleCount);
    }
}
