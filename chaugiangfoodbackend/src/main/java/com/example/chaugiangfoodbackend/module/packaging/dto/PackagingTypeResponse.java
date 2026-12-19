package com.example.chaugiangfoodbackend.module.packaging.dto;

import com.example.chaugiangfoodbackend.entity.PackagingType;

import java.util.List;

public record PackagingTypeResponse(
        Long id,
        String code,
        String kind,
        String material,
        Integer sizeMl,
        String style,
        Integer containerFeet,
        Integer sortOrder,
        List<PackagingOptionDto> options,
        long productCount
) {
    public static PackagingTypeResponse from(PackagingType type, long productCount) {
        return new PackagingTypeResponse(
                type.getId(),
                type.getCode(),
                type.getKind(),
                type.getMaterial(),
                type.getSizeMl(),
                type.getStyle(),
                type.getContainerFeet(),
                type.getSortOrder(),
                type.getOptions().stream().map(PackagingOptionDto::from).toList(),
                productCount
        );
    }
}
