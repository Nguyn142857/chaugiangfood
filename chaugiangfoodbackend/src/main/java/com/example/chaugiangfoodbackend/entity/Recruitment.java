package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "recruitment", uniqueConstraints = @UniqueConstraint(name = "uq_recruitment_position_code", columnNames = "position_code"))
@Getter
@Setter
@NoArgsConstructor
public class Recruitment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "position_code", nullable = false, length = 50)
    private String positionCode;

    @Column(name = "position_name", nullable = false)
    private String positionName;

    @Column(name = "position_name_en")
    private String positionNameEn;

    @Column(name = "position_name_zh")
    private String positionNameZh;

    @Column(length = 150)
    private String department;

    private String location;

    @Enumerated(EnumType.STRING)
    @Column(name = "employment_type", nullable = false, length = 20)
    private EmploymentType employmentType = EmploymentType.FULL_TIME;

    @Column(nullable = false)
    private Integer quantity = 1;

    @Column(nullable = false, columnDefinition = "LONGTEXT")
    private String requirements;

    @Column(name = "requirements_en", columnDefinition = "LONGTEXT")
    private String requirementsEn;

    @Column(name = "requirements_zh", columnDefinition = "LONGTEXT")
    private String requirementsZh;

    @Column(nullable = false, columnDefinition = "LONGTEXT")
    private String benefits;

    @Column(name = "benefits_en", columnDefinition = "LONGTEXT")
    private String benefitsEn;

    @Column(name = "benefits_zh", columnDefinition = "LONGTEXT")
    private String benefitsZh;

    @Column(name = "salary_min", precision = 15, scale = 2)
    private BigDecimal salaryMin;

    @Column(name = "salary_max", precision = 15, scale = 2)
    private BigDecimal salaryMax;

    private LocalDate deadline;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private RecruitmentStatus status = RecruitmentStatus.DRAFT;

    @Column(name = "created_by")
    private Long createdBy;

    @Column(name = "updated_by")
    private Long updatedBy;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
}
