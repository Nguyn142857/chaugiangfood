package com.example.chaugiangfoodbackend.module.contact.service;

import com.example.chaugiangfoodbackend.entity.Customer;
import com.example.chaugiangfoodbackend.entity.CustomerStatus;
import com.example.chaugiangfoodbackend.module.contact.dto.ContactRequest;
import com.example.chaugiangfoodbackend.repository.CustomerRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ContactService {
    private final CustomerRepository customerRepository;

    public ContactService(CustomerRepository customerRepository) {
        this.customerRepository = customerRepository;
    }

    @Transactional
    public Long create(ContactRequest request) {
        Customer customer = new Customer();
        customer.setFullName(request.fullName());
        customer.setPhone(request.phone());
        customer.setEmail(request.email());
        customer.setSubject(request.subject());
        customer.setSupportInfo(request.supportInfo());
        customer.setSourcePage(request.sourcePage());
        customer.setStatus(CustomerStatus.UNANSWERED);
        return customerRepository.save(customer).getId();
    }
}
