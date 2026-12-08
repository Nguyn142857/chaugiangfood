package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.ApplicationStatus;
import com.example.chaugiangfoodbackend.entity.RecruitmentApplication;

import java.time.LocalDateTime;

public record AdminApplicationResponse(
        Long id,
        Long recruitmentId,
        String fullName,
        String email,
        String phone,
        String coverLetter,
        boolean hasCv,
        ApplicationStatus status,
        String internalNote,
        LocalDateTime appliedAt,
        LocalDateTime reviewedAt
) {
    public static AdminApplicationResponse from(RecruitmentApplication application) {
        return new AdminApplicationResponse(application.getId(), application.getRecruitmentId(),
                application.getFullName(), application.getEmail(), application.getPhone(),
                application.getCoverLetter(), application.getCvUrl() != null && !application.getCvUrl().isBlank(),
                application.getStatus(), application.getInternalNote(), application.getAppliedAt(),
                application.getReviewedAt());
    }
}
