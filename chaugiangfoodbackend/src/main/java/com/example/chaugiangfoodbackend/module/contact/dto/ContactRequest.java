package com.example.chaugiangfoodbackend.module.contact.dto;

import com.example.chaugiangfoodbackend.entity.InquiryType;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ContactRequest(
        @NotBlank @Size(max = 255) String fullName,
        @Size(max = 255) String companyName,
        @NotBlank @Size(max = 25) String phone,
        @Email @Size(max = 190) String email,
        @Size(max = 255) String subject,
        InquiryType inquiryType,
        @NotBlank String supportInfo,
        @Size(max = 255) String sourcePage
) {}
