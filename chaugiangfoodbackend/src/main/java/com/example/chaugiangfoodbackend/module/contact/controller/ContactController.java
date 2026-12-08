package com.example.chaugiangfoodbackend.module.contact.controller;

import com.example.chaugiangfoodbackend.module.contact.dto.ContactRequest;
import com.example.chaugiangfoodbackend.module.contact.service.ContactService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/contacts")
public class ContactController {
    private final ContactService contactService;

    public ContactController(ContactService contactService) {
        this.contactService = contactService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public Map<String, Long> submit(@Valid @RequestBody ContactRequest request) {
        return Map.of("id", contactService.create(request));
    }
}
