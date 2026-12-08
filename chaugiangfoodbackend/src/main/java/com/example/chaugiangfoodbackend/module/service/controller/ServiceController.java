package com.example.chaugiangfoodbackend.module.service.controller;

import com.example.chaugiangfoodbackend.module.service.dto.ServiceResponse;
import com.example.chaugiangfoodbackend.module.service.service.WebsiteService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/services")
public class ServiceController {
    private final WebsiteService websiteService;

    public ServiceController(WebsiteService websiteService) {
        this.websiteService = websiteService;
    }

    @GetMapping
    public List<ServiceResponse> getServices() {
        return websiteService.getPublishedServices().stream()
                .map(ServiceResponse::from).toList();
    }
}
