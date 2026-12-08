package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.Recruitment;
import com.example.chaugiangfoodbackend.entity.RecruitmentStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface RecruitmentRepository extends JpaRepository<Recruitment, Long> {
    List<Recruitment> findByStatusOrderByDeadlineAsc(RecruitmentStatus status);
    Optional<Recruitment> findByIdAndStatus(Long id, RecruitmentStatus status);
}
