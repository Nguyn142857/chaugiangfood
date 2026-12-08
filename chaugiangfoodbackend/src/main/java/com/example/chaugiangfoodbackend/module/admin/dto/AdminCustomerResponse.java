package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.Customer;
import com.example.chaugiangfoodbackend.entity.CustomerStatus;

import java.time.LocalDateTime;

public record AdminCustomerResponse(
        Long id,
        String fullName,
        String phone,
        String email,
        String subject,
        String supportInfo,
        String sourcePage,
        CustomerStatus status,
        String responseNote,
        LocalDateTime sentAt,
        LocalDateTime respondedAt
) {
    public static AdminCustomerResponse from(Customer customer) {
        return new AdminCustomerResponse(customer.getId(), customer.getFullName(), customer.getPhone(),
                customer.getEmail(), customer.getSubject(), customer.getSupportInfo(), customer.getSourcePage(),
                customer.getStatus(), customer.getResponseNote(), customer.getSentAt(), customer.getRespondedAt());
    }
}
