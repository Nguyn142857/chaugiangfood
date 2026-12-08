package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.EmploymentType;
import com.example.chaugiangfoodbackend.entity.Recruitment;
import com.example.chaugiangfoodbackend.entity.RecruitmentStatus;

import java.math.BigDecimal;
import java.time.LocalDate;

public record AdminRecruitmentResponse(
        Long id,
        String positionCode,
        String positionName,
        String positionNameEn,
        String department,
        String location,
        EmploymentType employmentType,
        Integer quantity,
        String requirements,
        String requirementsEn,
        String benefits,
        String benefitsEn,
        BigDecimal salaryMin,
        BigDecimal salaryMax,
        LocalDate deadline,
        RecruitmentStatus status
) {
    public static AdminRecruitmentResponse from(Recruitment item) {
        return new AdminRecruitmentResponse(item.getId(), item.getPositionCode(), item.getPositionName(),
                item.getPositionNameEn(), item.getDepartment(), item.getLocation(), item.getEmploymentType(),
                item.getQuantity(), item.getRequirements(), item.getRequirementsEn(), item.getBenefits(),
                item.getBenefitsEn(), item.getSalaryMin(), item.getSalaryMax(), item.getDeadline(), item.getStatus());
    }
}
