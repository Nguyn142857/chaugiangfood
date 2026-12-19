package com.example.chaugiangfoodbackend.module.productspec.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

/** Thêm / sửa một mốc hạn sử dụng (số tháng). */
public record ShelfLifeOptionRequest(@NotNull @Positive @Max(120) Integer months) {
}
