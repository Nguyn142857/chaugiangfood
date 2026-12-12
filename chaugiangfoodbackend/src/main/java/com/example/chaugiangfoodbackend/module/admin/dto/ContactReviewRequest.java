package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.ContactStatus;
import jakarta.validation.constraints.NotNull;

public record ContactReviewRequest(@NotNull ContactStatus status, String responseNote) {}
