package com.example.chaugiangfoodbackend.module.translation.service;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class GoogleTranslationServiceTest {
    @Test
    void rejectsTranslationWhenApiKeyIsNotConfigured() {
        GoogleTranslationService service = new GoogleTranslationService("");

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> service.translate(List.of("Xin chào"), "en")
        );

        assertEquals(HttpStatus.SERVICE_UNAVAILABLE, exception.getStatusCode());
    }
}
