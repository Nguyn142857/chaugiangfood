package com.example.chaugiangfoodbackend.module.translation.service;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;

@Component
public class TranslationRateLimiter {
    private static final long WINDOW_MILLIS = 60_000;
    private static final int MAX_CHARACTERS_PER_WINDOW = 50_000;
    private static final int MAX_TRACKED_CLIENTS = 10_000;

    private final Map<String, UsageWindow> clients = new HashMap<>();

    public synchronized void consume(String clientAddress, int characterCount) {
        long now = System.currentTimeMillis();
        removeExpiredClients(now);

        String address = clientAddress == null || clientAddress.isBlank() ? "unknown" : clientAddress;
        UsageWindow window = clients.get(address);
        if (window == null || now - window.startedAt() >= WINDOW_MILLIS) {
            if (window == null && clients.size() >= MAX_TRACKED_CLIENTS) {
                throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS, "Translation capacity is busy");
            }
            window = new UsageWindow(now, 0);
        }

        if (window.characters() + characterCount > MAX_CHARACTERS_PER_WINDOW) {
            throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS, "Translation rate limit exceeded");
        }
        clients.put(address, new UsageWindow(window.startedAt(), window.characters() + characterCount));
    }

    private void removeExpiredClients(long now) {
        Iterator<Map.Entry<String, UsageWindow>> iterator = clients.entrySet().iterator();
        while (iterator.hasNext()) {
            if (now - iterator.next().getValue().startedAt() >= WINDOW_MILLIS) {
                iterator.remove();
            }
        }
    }

    private record UsageWindow(long startedAt, int characters) {
    }
}
