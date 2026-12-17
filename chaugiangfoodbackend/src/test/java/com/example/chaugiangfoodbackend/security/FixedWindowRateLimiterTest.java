package com.example.chaugiangfoodbackend.security;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class FixedWindowRateLimiterTest {
    @Test
    void blocksAfterLimitAndResetsAfterWindow() {
        FixedWindowRateLimiter limiter = new FixedWindowRateLimiter(100);

        for (int i = 0; i < 3; i++) {
            assertEquals(0, limiter.tryAcquire("login:1.2.3.4", 3, 60_000, 1_000));
        }
        long retryAfter = limiter.tryAcquire("login:1.2.3.4", 3, 60_000, 31_000);
        assertEquals(30, retryAfter);

        assertEquals(0, limiter.tryAcquire("login:1.2.3.4", 3, 60_000, 61_000));
    }

    @Test
    void tracksClientsIndependently() {
        FixedWindowRateLimiter limiter = new FixedWindowRateLimiter(100);

        assertEquals(0, limiter.tryAcquire("contact:a", 1, 60_000, 0));
        assertTrue(limiter.tryAcquire("contact:a", 1, 60_000, 0) > 0);
        assertEquals(0, limiter.tryAcquire("contact:b", 1, 60_000, 0));
    }

    @Test
    void rejectsNewClientsWhenTableIsFullOfActiveWindows() {
        FixedWindowRateLimiter limiter = new FixedWindowRateLimiter(1);

        assertEquals(0, limiter.tryAcquire("a", 5, 60_000, 0));
        assertTrue(limiter.tryAcquire("b", 5, 60_000, 0) > 0);
        assertEquals(0, limiter.tryAcquire("b", 5, 60_000, 60_000));
    }
}
