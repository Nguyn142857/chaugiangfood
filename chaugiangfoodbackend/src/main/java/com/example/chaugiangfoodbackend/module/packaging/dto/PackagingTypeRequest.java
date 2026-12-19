package com.example.chaugiangfoodbackend.module.packaging.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.util.List;

/**
 * Thêm / sửa loại bao bì = chất liệu + kiểu (tùy chọn) + dung tích. Loại vỏ suy ra từ chất liệu.
 * Mã chỉ đặt lúc tạo, VD CAN_330_SLEEK.
 */
public record PackagingTypeRequest(
        @NotBlank @Pattern(regexp = "[A-Z0-9_]{2,30}") String code,
        @NotBlank @Size(max = 20) String material,
        @NotNull @Positive @Max(10000) Integer sizeMl,
        @Size(max = 20) String style,
        Integer containerFeet,
        Integer sortOrder,
        @NotNull @Size(max = 10) List<@NotNull @Valid PackagingOptionDto> options
) {
}
