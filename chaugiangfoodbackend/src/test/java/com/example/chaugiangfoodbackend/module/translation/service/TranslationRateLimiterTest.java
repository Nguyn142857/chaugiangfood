package com.example.chaugiangfoodbackend.module.translation.service;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class TranslationRateLimiterTest {
    @Test
    void limitsCharactersPerClientPerMinute() {
        TranslationRateLimiter rateLimiter = new TranslationRateLimiter();
        rateLimiter.consume("127.0.0.1", 50_000);

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> rateLimiter.consume("127.0.0.1", 1)
        );

        assertEquals(HttpStatus.TOO_MANY_REQUESTS, exception.getStatusCode());
    }
}
