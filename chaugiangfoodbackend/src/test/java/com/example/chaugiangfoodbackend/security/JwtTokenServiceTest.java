package com.example.chaugiangfoodbackend.security;

import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.BadCredentialsException;
import tools.jackson.databind.ObjectMapper;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class JwtTokenServiceTest {
    private final JwtTokenService tokenService =
            new JwtTokenService("test-secret-that-is-at-least-32-bytes-long", 3600, new ObjectMapper());

    @Test
    void createsAndValidatesTokenForSubject() {
        String token = tokenService.createToken("admin@example.com");

        assertEquals("admin@example.com", tokenService.validateAndGetSubject(token));
    }

    @Test
    void rejectsTokenWhoseSignatureWasChanged() {
        String token = tokenService.createToken("admin@example.com");
        String tamperedToken = token.substring(0, token.length() - 1)
                + (token.endsWith("a") ? "b" : "a");

        assertThrows(BadCredentialsException.class, () -> tokenService.validateAndGetSubject(tamperedToken));
    }
}
