package com.example.chaugiangfoodbackend.module.productspec.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** Thêm / sửa một mô hình nguyên liệu. Mã chỉ đặt lúc tạo, VD OEM_ODM. */
public record ProductionModelRequest(
        @NotBlank @Pattern(regexp = "[A-Z0-9_]{2,20}") String code,
        @NotBlank @Size(max = 100) String name,
        @Size(max = 100) String nameEn,
        @Size(max = 100) String nameZh,
        Integer sortOrder
) {
}
