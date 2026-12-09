package com.example.chaugiangfoodbackend.module.translation.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.util.List;

public record TranslationRequest(
        @NotEmpty
        @Size(max = 100)
        List<@NotBlank @Size(max = 25_000) String> texts,
        @NotBlank
        @Pattern(regexp = "en|zh-CN")
        String targetLanguage
) {
}
