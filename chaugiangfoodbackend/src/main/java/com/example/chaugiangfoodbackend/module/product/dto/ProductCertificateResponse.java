package com.example.chaugiangfoodbackend.module.product.dto;

import com.example.chaugiangfoodbackend.entity.CompanyCertification;

/** Một chứng nhận trong thư viện mà sản phẩm đã chọn. */
public record ProductCertificateResponse(Long id, String name, String imageUrl) {
    public static ProductCertificateResponse from(CompanyCertification certification) {
        return new ProductCertificateResponse(
                certification.getId(), certification.getCertName(), certification.getCertificateUrl());
    }
}
