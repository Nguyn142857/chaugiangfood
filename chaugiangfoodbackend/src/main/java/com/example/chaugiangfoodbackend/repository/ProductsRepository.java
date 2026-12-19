package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.Products;
import com.example.chaugiangfoodbackend.entity.ProductStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ProductsRepository extends JpaRepository<Products, Long> {
    @Query("""
            select p from Products p
            where p.deletedAt is null
              and (:status is null or p.status = :status)
              and (:featured is null or p.isFeatured = :featured)
              and (:categoryId is null or exists (
                   select mapping from ProductCategoryMapping mapping
                   where mapping.id.productId = p.id and mapping.id.categoryId = :categoryId))
              and (:keyword is null or
                   lower(p.name) like lower(concat('%', :keyword, '%')) or
                   lower(p.nameEn) like lower(concat('%', :keyword, '%')) or
                   lower(p.sku) like lower(concat('%', :keyword, '%')) or
                   lower(p.shortDescription) like lower(concat('%', :keyword, '%')) or
                   lower(p.shortDescriptionEn) like lower(concat('%', :keyword, '%')) or
                   exists (
                       select category from Category category
                       where (lower(category.name) like lower(concat('%', :keyword, '%')) or
                              lower(category.nameEn) like lower(concat('%', :keyword, '%')))
                         and exists (
                             select mapping from ProductCategoryMapping mapping
                             where mapping.id.productId = p.id
                               and mapping.id.categoryId = category.id))
              )
            """)
    Page<Products> search(@Param("keyword") String keyword,
                          @Param("status") ProductStatus status,
                          @Param("featured") Boolean featured,
                          @Param("categoryId") Long categoryId,
                          Pageable pageable);

    Optional<Products> findByIdAndDeletedAtIsNull(Long id);
    Optional<Products> findBySlugAndDeletedAtIsNull(String slug);
    boolean existsBySku(String sku);
    boolean existsBySlug(String slug);
    boolean existsBySkuAndIdNot(String sku, Long id);
    boolean existsBySlugAndIdNot(String slug, Long id);
    long countByDeletedAtIsNull();
    long countByStatusAndDeletedAtIsNull(ProductStatus status);
    List<Products> findByStatusAndDeletedAtIsNull(ProductStatus status);

    /** Số sản phẩm chưa xóa theo từng mã loại bao bì: [packagingType, count]. */
    @Query("""
            select p.packagingType, count(p) from Products p
            where p.deletedAt is null and p.packagingType is not null
            group by p.packagingType
            """)
    List<Object[]> countActiveProductsByPackagingType();

    @Query("select count(p) from Products p where p.deletedAt is null and p.packagingType = :code")
    long countActiveByPackagingType(@Param("code") String code);

    @Query("""
            select p.productionModel, count(p) from Products p
            where p.deletedAt is null and p.productionModel is not null
            group by p.productionModel
            """)
    List<Object[]> countActiveProductsByProductionModel();

    @Query("select count(p) from Products p where p.deletedAt is null and p.productionModel = :code")
    long countActiveByProductionModel(@Param("code") String code);

    @Query("""
            select p.shelfLifeMonths, count(p) from Products p
            where p.deletedAt is null and p.shelfLifeMonths is not null
            group by p.shelfLifeMonths
            """)
    List<Object[]> countActiveProductsByShelfLife();

    @Query("select count(p) from Products p where p.deletedAt is null and p.shelfLifeMonths = :months")
    long countActiveByShelfLife(@Param("months") Integer months);

    @Modifying
    @Query("update Products p set p.shelfLifeMonths = :newMonths where p.shelfLifeMonths = :oldMonths")
    int updateShelfLifeMonths(@Param("oldMonths") Integer oldMonths, @Param("newMonths") Integer newMonths);
}
