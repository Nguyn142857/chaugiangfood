package com.example.chaugiangfoodbackend.module.certification.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;

/** Thêm / sửa một chứng nhận trong thư viện. Bỏ trống certCode thì hệ thống tự sinh từ tên. */
public record CertificationRequest(
        @NotBlank @Size(max = 150) String certName,
        @Size(max = 50) String certCode,
        @Size(max = 255) String issuedBy,
        @Size(max = 100) String certificateNumber,
        LocalDate issuedDate,
        LocalDate validUntil,
        @Size(max = 500) String certificateUrl,
        @Size(max = 500) String notes
) {
}
