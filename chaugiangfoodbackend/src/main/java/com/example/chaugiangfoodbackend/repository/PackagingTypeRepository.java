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

    long countByMaterial(String material);

    long countByStyle(String style);

    /** Số loại bao bì theo từng chất liệu / kiểu: [code, count]. */
    @org.springframework.data.jpa.repository.Query("select t.material, count(t) from PackagingType t group by t.material")
    List<Object[]> countGroupByMaterial();

    @org.springframework.data.jpa.repository.Query(
            "select t.style, count(t) from PackagingType t where t.style is not null group by t.style")
    List<Object[]> countGroupByStyle();

    /** Đã có loại bao bì cùng chất liệu + kiểu + dung tích (kiểu null so khớp null). */
    @org.springframework.data.jpa.repository.Query("""
            select count(t) > 0 from PackagingType t
            where t.material = :material and t.sizeMl = :sizeMl
              and ((:style is null and t.style is null) or t.style = :style)
              and (:excludedId is null or t.id <> :excludedId)
            """)
    boolean existsCombination(@org.springframework.data.repository.query.Param("material") String material,
                              @org.springframework.data.repository.query.Param("style") String style,
                              @org.springframework.data.repository.query.Param("sizeMl") Integer sizeMl,
                              @org.springframework.data.repository.query.Param("excludedId") Long excludedId);
}
