package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.ApplicationStatus;
import jakarta.validation.constraints.NotNull;

public record ApplicationReviewRequest(@NotNull ApplicationStatus status, String internalNote) {}
