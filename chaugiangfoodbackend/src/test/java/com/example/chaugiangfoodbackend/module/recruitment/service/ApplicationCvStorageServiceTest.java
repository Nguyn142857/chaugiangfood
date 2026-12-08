package com.example.chaugiangfoodbackend.module.recruitment.service;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.core.io.Resource;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.nio.charset.StandardCharsets;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class ApplicationCvStorageServiceTest {
    @TempDir
    Path storageDirectory;

    @Test
    void storesUploadedCvUsingAnOpaqueName() throws Exception {
        ApplicationCvStorageService storage = new ApplicationCvStorageService(storageDirectory.toString());
        MockMultipartFile file = new MockMultipartFile(
                "cv", "candidate.pdf", "application/pdf", "%PDF-1.4\nsample cv".getBytes(StandardCharsets.UTF_8));

        String storedName = storage.store(file);
        Resource stored = storage.load(storedName);

        try (var input = stored.getInputStream()) {
            assertEquals("%PDF-1.4\nsample cv", new String(input.readAllBytes(), StandardCharsets.UTF_8));
        }
    }

    @Test
    void rejectsUnsupportedCvExtensions() {
        ApplicationCvStorageService storage = new ApplicationCvStorageService(storageDirectory.toString());
        MockMultipartFile file = new MockMultipartFile(
                "cv", "candidate.exe", "application/octet-stream", "not a CV".getBytes(StandardCharsets.UTF_8));

        assertThrows(ResponseStatusException.class, () -> storage.store(file));
    }

    @Test
    void rejectsContentThatDoesNotMatchTheFileExtension() {
        ApplicationCvStorageService storage = new ApplicationCvStorageService(storageDirectory.toString());
        MockMultipartFile file = new MockMultipartFile(
                "cv", "candidate.pdf", "application/pdf", "not a PDF".getBytes(StandardCharsets.UTF_8));

        assertThrows(ResponseStatusException.class, () -> storage.store(file));
    }
}
