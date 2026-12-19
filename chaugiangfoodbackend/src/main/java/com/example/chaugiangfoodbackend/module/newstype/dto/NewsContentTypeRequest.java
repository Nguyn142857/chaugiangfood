package com.example.chaugiangfoodbackend.module.newstype.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** Thêm / sửa loại nội dung bài viết. Mã chỉ đặt lúc tạo, VD EVENT; đường dẫn dạng chữ thường, VD event. */
public record NewsContentTypeRequest(
        @NotBlank @Pattern(regexp = "[A-Z0-9_]{2,20}") String code,
        @NotBlank @Pattern(regexp = "[a-z0-9]+(-[a-z0-9]+)*") @Size(max = 50) String urlSlug,
        @NotBlank @Size(max = 100) String name,
        @Size(max = 100) String nameEn,
        @Size(max = 100) String nameZh,
        Integer sortOrder
) {
}
