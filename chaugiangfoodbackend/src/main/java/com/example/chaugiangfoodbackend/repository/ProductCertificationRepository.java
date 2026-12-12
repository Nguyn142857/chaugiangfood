package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ProductCertification;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ProductCertificationRepository extends JpaRepository<ProductCertification, Long> {
    List<ProductCertification> findAllByProductIdIn(List<Long> productIds);
    List<ProductCertification> findAllByProductId(Long productId);
}
