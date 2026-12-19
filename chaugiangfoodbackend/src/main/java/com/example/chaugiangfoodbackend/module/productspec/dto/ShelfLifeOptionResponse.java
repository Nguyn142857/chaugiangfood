package com.example.chaugiangfoodbackend.module.productspec.dto;

import com.example.chaugiangfoodbackend.entity.ShelfLifeOption;

public record ShelfLifeOptionResponse(Long id, Integer months, long productCount) {
    public static ShelfLifeOptionResponse from(ShelfLifeOption option, long productCount) {
        return new ShelfLifeOptionResponse(option.getId(), option.getMonths(), productCount);
    }
}
