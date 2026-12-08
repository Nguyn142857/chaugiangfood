package com.example.chaugiangfoodbackend.module.recruitment.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ApplicationRequest(
        @NotBlank @Size(max = 255) String fullName,
        @NotBlank @Email @Size(max = 190) String email,
        @NotBlank @Size(max = 25) String phone,
        String coverLetter,
        @Size(max = 500) String cvUrl
) {}
