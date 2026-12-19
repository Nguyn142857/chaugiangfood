package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.EmploymentType;
import com.example.chaugiangfoodbackend.entity.RecruitmentStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.LocalDate;

public record AdminRecruitmentRequest(
        @NotBlank @Size(max = 50) String positionCode,
        @NotBlank @Size(max = 255) String positionName,
        @Size(max = 255) String positionNameEn,
        @Size(max = 255) String positionNameZh,
        @Size(max = 150) String department,
        @Size(max = 255) String location,
        @NotNull EmploymentType employmentType,
        @NotNull @Positive Integer quantity,
        @NotBlank String requirements,
        String requirementsEn,
        String requirementsZh,
        @NotBlank String benefits,
        String benefitsEn,
        String benefitsZh,
        @PositiveOrZero BigDecimal salaryMin,
        @PositiveOrZero BigDecimal salaryMax,
        LocalDate deadline,
        @NotNull RecruitmentStatus status
) {}
