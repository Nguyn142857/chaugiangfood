package com.example.chaugiangfoodbackend.module.packaging.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.util.List;

/** Thêm / sửa loại bao bì. Mã chỉ đặt lúc tạo, VD CAN_330_SLEEK. */
public record PackagingTypeRequest(
        @NotBlank @Pattern(regexp = "[A-Z0-9_]{2,30}") String code,
        @NotBlank @Size(max = 20) String kind,
        @NotNull @Positive @Max(10000) Integer sizeMl,
        @Pattern(regexp = "slim|standard|sleek|square") String style,
        Integer containerFeet,
        Integer sortOrder,
        @NotNull @Size(max = 10) List<@NotNull @Valid PackagingOptionDto> options
) {
}
