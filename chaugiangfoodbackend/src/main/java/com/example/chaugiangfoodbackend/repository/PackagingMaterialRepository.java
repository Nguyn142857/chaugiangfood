package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.PackagingMaterial;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface PackagingMaterialRepository extends JpaRepository<PackagingMaterial, Long> {
    List<PackagingMaterial> findAllByOrderBySortOrderAscIdAsc();

    Optional<PackagingMaterial> findByCode(String code);

    boolean existsByCode(String code);

    long countByKindCode(String kindCode);

    /** Số chất liệu theo từng loại vỏ: [kindCode, count]. */
    @Query("select m.kindCode, count(m) from PackagingMaterial m group by m.kindCode")
    List<Object[]> countGroupByKind();
}
