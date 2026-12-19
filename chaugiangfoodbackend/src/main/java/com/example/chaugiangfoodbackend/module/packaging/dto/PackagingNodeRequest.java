package com.example.chaugiangfoodbackend.module.packaging.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Thêm / sửa chất liệu hoặc kiểu bao bì. parentCode: mã loại vỏ (với chất liệu) hoặc mã chất liệu (với kiểu).
 * Mã chỉ đặt lúc tạo, chữ thường, VD aluminium, sleek.
 */
public record PackagingNodeRequest(
        @NotBlank @Pattern(regexp = "[a-z0-9_]{2,20}") String code,
        @NotBlank @Size(max = 20) String parentCode,
        @NotBlank @Size(max = 100) String name,
        @Size(max = 100) String nameEn,
        @Size(max = 100) String nameZh,
        Integer sortOrder
) {
}
