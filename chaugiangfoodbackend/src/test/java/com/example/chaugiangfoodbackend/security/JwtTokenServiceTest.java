package com.example.chaugiangfoodbackend.security;

import org.junit.jupiter.api.Test;
import org.springframework.security.authentication.BadCredentialsException;
import tools.jackson.databind.ObjectMapper;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class JwtTokenServiceTest {
    private static final long SIX_DAYS_SECONDS = 6 * 24 * 60 * 60;
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final JwtTokenService tokenService =
            new JwtTokenService("test-secret-that-is-at-least-32-bytes-long", SIX_DAYS_SECONDS, objectMapper);

    @Test
    void createsAndValidatesTokenForSubject() {
        String token = tokenService.createToken("admin@example.com");

        assertEquals("admin@example.com", tokenService.validateAndGetSubject(token));
    }

    @Test
    void setsTokenExpirationToSixDays() throws Exception {
        String token = tokenService.createToken("admin@example.com");
        String payloadJson = new String(Base64.getUrlDecoder().decode(token.split("\\.")[1]), StandardCharsets.UTF_8);
        Map<?, ?> claims = objectMapper.readValue(payloadJson, Map.class);

        long issuedAt = ((Number) claims.get("iat")).longValue();
        long expiresAt = ((Number) claims.get("exp")).longValue();
        assertEquals(SIX_DAYS_SECONDS, expiresAt - issuedAt);
    }

    @Test
    void rejectsTokenWhoseSignatureWasChanged() {
        String token = tokenService.createToken("admin@example.com");
        // Sửa ký tự đầu của chữ ký: ký tự cuối base64url có bit thừa nên đổi nó có thể không đổi chữ ký
        int signatureStart = token.lastIndexOf('.') + 1;
        char original = token.charAt(signatureStart);
        String tamperedToken = token.substring(0, signatureStart)
                + (original == 'A' ? 'B' : 'A')
                + token.substring(signatureStart + 1);

        assertThrows(BadCredentialsException.class, () -> tokenService.validateAndGetSubject(tamperedToken));
    }
}
