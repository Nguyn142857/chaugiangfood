package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ContactRequest;
import com.example.chaugiangfoodbackend.entity.ContactStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface ContactRequestRepository extends JpaRepository<ContactRequest, Long> {
    Page<ContactRequest> findAllByOrderBySentAtDesc(Pageable pageable);
    long countByStatus(ContactStatus status);
    long countBySentAtAfter(LocalDateTime since);

    @Query(value = """
            SELECT DATE_FORMAT(sent_at, '%Y-%m') AS period, COUNT(*) AS total
            FROM contact_requests
            WHERE sent_at >= :since
            GROUP BY DATE_FORMAT(sent_at, '%Y-%m')
            ORDER BY period
            """, nativeQuery = true)
    List<Object[]> countMonthlyContacts(@Param("since") LocalDateTime since);
}
