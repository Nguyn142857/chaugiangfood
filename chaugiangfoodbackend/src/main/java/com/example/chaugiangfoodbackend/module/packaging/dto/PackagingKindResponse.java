package com.example.chaugiangfoodbackend.module.packaging.dto;

import com.example.chaugiangfoodbackend.entity.PackagingKind;

public record PackagingKindResponse(
        Long id,
        String code,
        String name,
        String nameEn,
        String nameZh,
        String unit,
        String unitEn,
        String unitZh,
        Integer sortOrder,
        long packagingTypeCount
) {
    public static PackagingKindResponse from(PackagingKind kind, long packagingTypeCount) {
        return new PackagingKindResponse(kind.getId(), kind.getCode(), kind.getName(), kind.getNameEn(),
                kind.getNameZh(), kind.getUnit(), kind.getUnitEn(), kind.getUnitZh(), kind.getSortOrder(),
                packagingTypeCount);
    }
}
