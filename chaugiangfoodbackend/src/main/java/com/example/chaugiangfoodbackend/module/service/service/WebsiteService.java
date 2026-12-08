package com.example.chaugiangfoodbackend.module.service.service;

import com.example.chaugiangfoodbackend.entity.Service;
import com.example.chaugiangfoodbackend.entity.ServiceStatus;
import com.example.chaugiangfoodbackend.repository.ServiceRepository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@org.springframework.stereotype.Service
public class WebsiteService {
    private final ServiceRepository serviceRepository;

    public WebsiteService(ServiceRepository serviceRepository) {
        this.serviceRepository = serviceRepository;
    }

    @Transactional(readOnly = true)
    public List<Service> getPublishedServices() {
        return serviceRepository.findByStatusOrderBySortOrderAsc(ServiceStatus.PUBLISHED);
    }
}
