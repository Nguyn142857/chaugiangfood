package com.example.chaugiangfoodbackend.security;

import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.stereotype.Component;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Base64;
import java.util.Map;

@Component
public class JwtTokenService {
    private static final Base64.Encoder ENCODER = Base64.getUrlEncoder().withoutPadding();
    private static final Base64.Decoder DECODER = Base64.getUrlDecoder();
    private final byte[] secret;
    private final long expirationSeconds;
    private final ObjectMapper objectMapper;

    public JwtTokenService(@Value("${app.jwt.secret}") String secret,
                           @Value("${app.jwt.expiration-seconds:518400}") long expirationSeconds,
                           ObjectMapper objectMapper) {
        this.secret = secret.getBytes(StandardCharsets.UTF_8);
        if (this.secret.length < 32) {
            throw new IllegalArgumentException("app.jwt.secret must contain at least 32 bytes");
        }
        if (expirationSeconds < 60) {
            throw new IllegalArgumentException("JWT expiration must be at least 60 seconds");
        }
        this.expirationSeconds = expirationSeconds;
        this.objectMapper = objectMapper;
    }

    public String createToken(String subject) {
        long now = Instant.now().getEpochSecond();
        try {
            String header = encode(Map.of("alg", "HS256", "typ", "JWT"));
            String payload = encode(Map.of("sub", subject, "iat", now, "exp", now + expirationSeconds));
            String unsigned = header + "." + payload;
            return unsigned + "." + ENCODER.encodeToString(sign(unsigned));
        } catch (JacksonException exception) {
            throw new IllegalStateException("Could not create authentication token", exception);
        }
    }

    public String validateAndGetSubject(String token) {
        try {
            String[] parts = token.split("\\.", -1);
            if (parts.length != 3 || !java.security.MessageDigest.isEqual(
                    sign(parts[0] + "." + parts[1]), DECODER.decode(parts[2]))) {
                throw new BadCredentialsException("Invalid authentication token");
            }
            Map<?, ?> claims = objectMapper.readValue(DECODER.decode(parts[1]), Map.class);
            Object expiration = claims.get("exp");
            Object subject = claims.get("sub");
            if (!(expiration instanceof Number exp) || exp.longValue() <= Instant.now().getEpochSecond()
                    || !(subject instanceof String email) || email.isBlank()) {
                throw new BadCredentialsException("Expired or invalid authentication token");
            }
            return email;
        } catch (BadCredentialsException exception) {
            throw exception;
        } catch (Exception exception) {
            throw new BadCredentialsException("Invalid authentication token", exception);
        }
    }

    private String encode(Object value) throws JacksonException {
        return ENCODER.encodeToString(objectMapper.writeValueAsBytes(value));
    }

    private byte[] sign(String value) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret, "HmacSHA256"));
            return mac.doFinal(value.getBytes(StandardCharsets.US_ASCII));
        } catch (java.security.GeneralSecurityException exception) {
            throw new IllegalStateException("Could not sign authentication token", exception);
        }
    }
}
