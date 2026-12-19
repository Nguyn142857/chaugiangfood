package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.PackagingStyle;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PackagingStyleRepository extends JpaRepository<PackagingStyle, Long> {
    List<PackagingStyle> findAllByOrderBySortOrderAscIdAsc();

    Optional<PackagingStyle> findByCode(String code);

    boolean existsByCode(String code);

    long countByMaterialCode(String materialCode);
}
