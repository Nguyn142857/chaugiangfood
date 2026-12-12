package com.example.chaugiangfoodbackend.module.contact.service;

import com.example.chaugiangfoodbackend.entity.ContactStatus;
import com.example.chaugiangfoodbackend.entity.InquiryType;
import com.example.chaugiangfoodbackend.module.contact.dto.ContactRequest;
import com.example.chaugiangfoodbackend.repository.ContactRequestRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ContactService {
    private final ContactRequestRepository contactRequestRepository;

    public ContactService(ContactRequestRepository contactRequestRepository) {
        this.contactRequestRepository = contactRequestRepository;
    }

    @Transactional
    public Long create(ContactRequest request) {
        com.example.chaugiangfoodbackend.entity.ContactRequest contactRequest =
                new com.example.chaugiangfoodbackend.entity.ContactRequest();
        contactRequest.setFullName(request.fullName());
        contactRequest.setCompanyName(request.companyName());
        contactRequest.setPhone(request.phone());
        contactRequest.setEmail(request.email());
        contactRequest.setSubject(request.subject());
        contactRequest.setInquiryType(request.inquiryType() == null
                ? resolveInquiryType(request.subject()) : request.inquiryType());
        contactRequest.setSupportInfo(request.supportInfo());
        contactRequest.setSourcePage(request.sourcePage());
        contactRequest.setStatus(ContactStatus.UNANSWERED);
        return contactRequestRepository.save(contactRequest).getId();
    }

    private InquiryType resolveInquiryType(String subject) {
        if (subject == null) return InquiryType.GENERAL;
        String normalized = subject.toUpperCase();
        if (normalized.contains("OEM") || normalized.contains("ODM")) return InquiryType.OEM_ODM;
        if (normalized.contains("WHOLESALE")) return InquiryType.WHOLESALE;
        if (normalized.contains("CATALOG") || normalized.contains("SAMPLE")) return InquiryType.CATALOG_SAMPLE;
        return InquiryType.GENERAL;
    }
}
