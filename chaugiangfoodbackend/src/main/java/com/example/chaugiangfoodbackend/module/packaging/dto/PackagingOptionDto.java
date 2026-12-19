package com.example.chaugiangfoodbackend.module.packaging.dto;

import com.example.chaugiangfoodbackend.entity.PackagingOption;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

/** Một cách đóng thùng; cartonsPerContainer bỏ trống khi chưa có số liệu. */
public record PackagingOptionDto(
        @NotNull @Positive @Max(1000) Integer unitsPerCarton,
        @Positive @Max(100000) Integer cartonsPerContainer
) {
    public static PackagingOptionDto from(PackagingOption option) {
        return new PackagingOptionDto(option.getUnitsPerCarton(), option.getCartonsPerContainer());
    }
}
