package com.example.chaugiangfoodbackend.module.recruitment.dto;

import com.example.chaugiangfoodbackend.entity.EmploymentType;
import com.example.chaugiangfoodbackend.entity.Recruitment;

import java.math.BigDecimal;
import java.time.LocalDate;

public record RecruitmentResponse(Long id, String positionCode, String positionName, String positionNameEn,
                                  String positionNameZh,
                                  String department, String location, EmploymentType employmentType,
                                  Integer quantity, String requirements, String requirementsEn,
                                  String requirementsZh,
                                  String benefits, String benefitsEn, String benefitsZh,
                                  BigDecimal salaryMin, BigDecimal salaryMax,
                                  LocalDate deadline) {
    public static RecruitmentResponse from(Recruitment item) {
        return new RecruitmentResponse(item.getId(), item.getPositionCode(), item.getPositionName(),
                item.getPositionNameEn(), item.getPositionNameZh(),
                item.getDepartment(), item.getLocation(), item.getEmploymentType(), item.getQuantity(),
                item.getRequirements(), item.getRequirementsEn(), item.getRequirementsZh(),
                item.getBenefits(), item.getBenefitsEn(), item.getBenefitsZh(),
                item.getSalaryMin(), item.getSalaryMax(), item.getDeadline());
    }
}
