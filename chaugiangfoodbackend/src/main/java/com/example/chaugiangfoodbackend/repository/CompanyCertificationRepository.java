package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.CompanyCertification;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CompanyCertificationRepository extends JpaRepository<CompanyCertification, Long> {
    List<CompanyCertification> findAllByOrderByCertNameAsc();

    boolean existsByCertCode(String certCode);

    boolean existsByCertCodeAndIdNot(String certCode, Long id);
}
