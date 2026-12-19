package com.example.chaugiangfoodbackend.module.admin.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

public record CategoryRequest(
        @NotBlank @Size(max = 255) String name,
        @Size(max = 255) String nameEn,
        @Size(max = 255) String nameZh,
        @NotBlank @Size(max = 255) String slug,
        String description,
        String descriptionEn,
        String descriptionZh,
        @Size(max = 500) String imageUrl,
        @NotNull @PositiveOrZero Integer sortOrder,
        @NotNull Boolean active
) {
}
