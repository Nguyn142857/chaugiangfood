package com.example.chaugiangfoodbackend.module.packaging.dto;

import com.example.chaugiangfoodbackend.entity.PackagingMaterial;
import com.example.chaugiangfoodbackend.entity.PackagingStyle;

/**
 * Chất liệu hoặc kiểu bao bì. parentCode: mã loại vỏ (chất liệu) / mã chất liệu (kiểu).
 * childCount: số kiểu của chất liệu; packagingTypeCount: số loại bao bì đang dùng.
 */
public record PackagingNodeResponse(
        Long id,
        String code,
        String parentCode,
        String name,
        String nameEn,
        String nameZh,
        Integer sortOrder,
        long childCount,
        long packagingTypeCount
) {
    public static PackagingNodeResponse from(PackagingMaterial material, long styleCount, long packagingTypeCount) {
        return new PackagingNodeResponse(material.getId(), material.getCode(), material.getKindCode(),
                material.getName(), material.getNameEn(), material.getNameZh(), material.getSortOrder(),
                styleCount, packagingTypeCount);
    }

    public static PackagingNodeResponse from(PackagingStyle style, long packagingTypeCount) {
        return new PackagingNodeResponse(style.getId(), style.getCode(), style.getMaterialCode(),
                style.getName(), style.getNameEn(), style.getNameZh(), style.getSortOrder(),
                0, packagingTypeCount);
    }
}
