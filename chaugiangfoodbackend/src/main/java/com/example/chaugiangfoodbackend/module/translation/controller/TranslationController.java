package com.example.chaugiangfoodbackend.module.translation.controller;

import com.example.chaugiangfoodbackend.module.translation.dto.TranslationRequest;
import com.example.chaugiangfoodbackend.module.translation.dto.TranslationResponse;
import com.example.chaugiangfoodbackend.module.translation.service.GoogleTranslationService;
import com.example.chaugiangfoodbackend.module.translation.service.TranslationRateLimiter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/translations")
public class TranslationController {
    private final GoogleTranslationService translationService;
    private final TranslationRateLimiter rateLimiter;

    public TranslationController(
            GoogleTranslationService translationService,
            TranslationRateLimiter rateLimiter
    ) {
        this.translationService = translationService;
        this.rateLimiter = rateLimiter;
    }

    @PostMapping
    public TranslationResponse translate(
            @Valid @RequestBody TranslationRequest request,
            HttpServletRequest servletRequest
    ) {
        int characterCount = request.texts().stream().mapToInt(String::length).sum();
        if (characterCount > 25_000) {
            throw new ResponseStatusException(HttpStatus.PAYLOAD_TOO_LARGE, "Translation request is too large");
        }

        rateLimiter.consume(servletRequest.getRemoteAddr(), characterCount);
        return new TranslationResponse(
                translationService.translate(request.texts(), request.targetLanguage())
        );
    }
}
