package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.Recruitment;
import com.example.chaugiangfoodbackend.entity.RecruitmentStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface RecruitmentRepository extends JpaRepository<Recruitment, Long> {
    List<Recruitment> findByStatusOrderByDeadlineAsc(RecruitmentStatus status);
    Optional<Recruitment> findByIdAndStatus(Long id, RecruitmentStatus status);
    Page<Recruitment> findAllByOrderByCreatedAtDesc(Pageable pageable);
    boolean existsByPositionCode(String positionCode);
    boolean existsByPositionCodeAndIdNot(String positionCode, Long id);
    long countByStatus(RecruitmentStatus status);
}
