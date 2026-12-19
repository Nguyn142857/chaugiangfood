package com.example.chaugiangfoodbackend.module.productspec.dto;

import com.example.chaugiangfoodbackend.entity.ProductionModel;

public record ProductionModelResponse(
        Long id,
        String code,
        String name,
        String nameEn,
        String nameZh,
        Integer sortOrder,
        long productCount
) {
    public static ProductionModelResponse from(ProductionModel model, long productCount) {
        return new ProductionModelResponse(model.getId(), model.getCode(), model.getName(), model.getNameEn(),
                model.getNameZh(), model.getSortOrder(), productCount);
    }
}
