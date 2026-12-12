package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.ContactRequest;
import com.example.chaugiangfoodbackend.entity.ContactStatus;
import com.example.chaugiangfoodbackend.entity.InquiryType;

import java.time.LocalDateTime;

public record AdminCustomerResponse(
        Long id,
        String fullName,
        String companyName,
        String phone,
        String email,
        String subject,
        String supportInfo,
        String sourcePage,
        InquiryType inquiryType,
        ContactStatus status,
        String responseNote,
        LocalDateTime sentAt,
        LocalDateTime respondedAt
) {
    public static AdminCustomerResponse from(ContactRequest contactRequest) {
        return new AdminCustomerResponse(contactRequest.getId(), contactRequest.getFullName(),
                contactRequest.getCompanyName(), contactRequest.getPhone(), contactRequest.getEmail(),
                contactRequest.getSubject(), contactRequest.getSupportInfo(), contactRequest.getSourcePage(),
                contactRequest.getInquiryType(), contactRequest.getStatus(), contactRequest.getResponseNote(),
                contactRequest.getSentAt(), contactRequest.getRespondedAt());
    }
}
