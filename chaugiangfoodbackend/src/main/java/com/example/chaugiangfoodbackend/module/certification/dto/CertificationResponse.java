package com.example.chaugiangfoodbackend.module.certification.dto;

import com.example.chaugiangfoodbackend.entity.CompanyCertification;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record CertificationResponse(
        Long id,
        String certCode,
        String certName,
        String issuedBy,
        String certificateNumber,
        LocalDate issuedDate,
        LocalDate validUntil,
        String certificateUrl,
        String notes,
        long productCount,
        LocalDateTime createdAt
) {
    public static CertificationResponse from(CompanyCertification certification, long productCount) {
        return new CertificationResponse(
                certification.getId(),
                certification.getCertCode(),
                certification.getCertName(),
                certification.getIssuedBy(),
                certification.getCertificateNumber(),
                certification.getIssuedDate(),
                certification.getValidUntil(),
                certification.getCertificateUrl(),
                certification.getNotes(),
                productCount,
                certification.getCreatedAt()
        );
    }
}
