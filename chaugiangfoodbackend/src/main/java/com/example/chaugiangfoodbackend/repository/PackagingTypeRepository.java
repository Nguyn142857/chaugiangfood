package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.PackagingType;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PackagingTypeRepository extends JpaRepository<PackagingType, Long> {
    @EntityGraph(attributePaths = "options")
    List<PackagingType> findAllByOrderBySortOrderAscKindAscSizeMlAscIdAsc();

    boolean existsByCode(String code);

    boolean existsByCodeAndIdNot(String code, Long id);

    long countByKind(String kind);

    /** Số loại bao bì theo từng loại vỏ: [kind, count]. */
    @org.springframework.data.jpa.repository.Query("select t.kind, count(t) from PackagingType t group by t.kind")
    List<Object[]> countGroupByKind();
}
