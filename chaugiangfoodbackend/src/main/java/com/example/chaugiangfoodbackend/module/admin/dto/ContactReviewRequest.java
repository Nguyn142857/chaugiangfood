package com.example.chaugiangfoodbackend.module.admin.dto;

import com.example.chaugiangfoodbackend.entity.CustomerStatus;
import jakarta.validation.constraints.NotNull;

public record ContactReviewRequest(@NotNull CustomerStatus status, String responseNote) {}
