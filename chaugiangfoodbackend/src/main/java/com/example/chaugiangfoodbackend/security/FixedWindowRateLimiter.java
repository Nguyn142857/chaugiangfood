package com.example.chaugiangfoodbackend.security;

import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Bộ đếm theo cửa sổ thời gian cố định, lưu trong bộ nhớ.
 * Phù hợp khi chạy một instance backend; nếu chạy nhiều instance cần chuyển sang Redis.
 */
public class FixedWindowRateLimiter {
    private final int maxTrackedKeys;
    private final Map<String, Window> windows = new LinkedHashMap<>();

    public FixedWindowRateLimiter(int maxTrackedKeys) {
        this.maxTrackedKeys = maxTrackedKeys;
    }

    /**
     * @return 0 nếu được phép; ngược lại là số giây cần chờ trước khi thử lại.
     */
    public synchronized long tryAcquire(String key, int maxRequests, long windowMillis, long nowMillis) {
        Window window = windows.get(key);
        if (window == null || nowMillis - window.startedAt >= windowMillis) {
            if (window == null && windows.size() >= maxTrackedKeys) {
                removeExpired(windowMillis, nowMillis);
                if (windows.size() >= maxTrackedKeys) {
                    // Bảng đầy: từ chối thay vì để bộ nhớ tăng không giới hạn
                    return Math.max(1, windowMillis / 1000);
                }
            }
            window = new Window(nowMillis);
            windows.put(key, window);
        }

        if (window.count >= maxRequests) {
            long remaining = windowMillis - (nowMillis - window.startedAt);
            return Math.max(1, (remaining + 999) / 1000);
        }
        window.count++;
        return 0;
    }

    private void removeExpired(long windowMillis, long nowMillis) {
        Iterator<Window> iterator = windows.values().iterator();
        while (iterator.hasNext()) {
            if (nowMillis - iterator.next().startedAt >= windowMillis) {
                iterator.remove();
            }
        }
    }

    private static final class Window {
        private final long startedAt;
        private int count;

        private Window(long startedAt) {
            this.startedAt = startedAt;
        }
    }
}
