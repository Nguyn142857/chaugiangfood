package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.PackagingKind;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PackagingKindRepository extends JpaRepository<PackagingKind, Long> {
    List<PackagingKind> findAllByOrderBySortOrderAscIdAsc();

    boolean existsByCode(String code);
}
