package com.example.chaugiangfoodbackend.module.packaging.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** Thêm / sửa loại vỏ. Mã chỉ đặt lúc tạo, chữ thường, VD glass. */
public record PackagingKindRequest(
        @NotBlank @Pattern(regexp = "[a-z0-9_]{2,20}") String code,
        @NotBlank @Size(max = 100) String name,
        @Size(max = 100) String nameEn,
        @Size(max = 100) String nameZh,
        @NotBlank @Size(max = 30) String unit,
        @Size(max = 30) String unitEn,
        @Size(max = 30) String unitZh,
        Integer sortOrder
) {
}
