package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.Service;
import com.example.chaugiangfoodbackend.entity.ServiceStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ServiceRepository extends JpaRepository<Service, Long> {
    List<Service> findByStatusOrderBySortOrderAsc(ServiceStatus status);
}
