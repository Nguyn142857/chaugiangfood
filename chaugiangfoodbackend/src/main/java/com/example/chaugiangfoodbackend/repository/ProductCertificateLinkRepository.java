package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ProductCertificateLink;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.Collection;
import java.util.List;

public interface ProductCertificateLinkRepository extends JpaRepository<ProductCertificateLink, Long> {
    List<ProductCertificateLink> findAllByProductIdOrderBySortOrderAscIdAsc(Long productId);

    List<ProductCertificateLink> findAllByProductIdInOrderBySortOrderAscIdAsc(Collection<Long> productIds);

    /** Số sản phẩm (chưa xóa) đang dùng từng chứng nhận: [companyCertificationId, count]. */
    @Query("""
            select link.companyCertificationId, count(link)
            from ProductCertificateLink link
            join Products product on product.id = link.productId
            where product.deletedAt is null
            group by link.companyCertificationId
            """)
    List<Object[]> countActiveProductsByCertification();
}
