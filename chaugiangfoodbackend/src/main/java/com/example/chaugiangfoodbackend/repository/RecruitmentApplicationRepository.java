package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ApplicationStatus;
import com.example.chaugiangfoodbackend.entity.RecruitmentApplication;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface RecruitmentApplicationRepository extends JpaRepository<RecruitmentApplication, Long> {
    Page<RecruitmentApplication> findAllByOrderByAppliedAtDesc(Pageable pageable);
    long countByStatus(ApplicationStatus status);
    long countByAppliedAtAfter(LocalDateTime since);

    @Query(value = """
            SELECT DATE_FORMAT(applied_at, '%Y-%m') AS period, COUNT(*) AS total
            FROM recruitment_applications
            WHERE applied_at >= :since
            GROUP BY DATE_FORMAT(applied_at, '%Y-%m')
            ORDER BY period
            """, nativeQuery = true)
    List<Object[]> countMonthlyApplications(@Param("since") LocalDateTime since);
}
