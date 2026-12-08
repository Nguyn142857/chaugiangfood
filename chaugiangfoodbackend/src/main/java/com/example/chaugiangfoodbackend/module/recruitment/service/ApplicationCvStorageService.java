package com.example.chaugiangfoodbackend.module.recruitment.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

@Service
public class ApplicationCvStorageService {
    private static final long MAX_FILE_SIZE = 5L * 1024 * 1024;
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("pdf", "doc", "docx");
    private final Path storageDirectory;

    public ApplicationCvStorageService(
            @Value("${app.cv.storage-dir:${java.io.tmpdir}/chaugiangfood-private-cv}") String storageDirectory) {
        this.storageDirectory = Path.of(storageDirectory).toAbsolutePath().normalize();
    }

    public String store(MultipartFile file) {
        if (file == null || file.isEmpty() || file.getSize() > MAX_FILE_SIZE) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "CV file must be between 1 byte and 5 MB");
        }
        String originalName = file.getOriginalFilename();
        int extensionIndex = originalName == null ? -1 : originalName.lastIndexOf('.');
        String extension = extensionIndex < 0 ? "" : originalName.substring(extensionIndex + 1)
                .toLowerCase(Locale.ROOT);
        if (!ALLOWED_EXTENSIONS.contains(extension)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "CV must be a PDF, DOC, or DOCX file");
        }

        String storedName = UUID.randomUUID() + "." + extension;
        try {
            byte[] signature;
            try (var input = file.getInputStream()) {
                signature = input.readNBytes(8);
            }
            if (!hasValidSignature(extension, signature)) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "CV file content does not match its format");
            }
            Files.createDirectories(storageDirectory);
            file.transferTo(storageDirectory.resolve(storedName));
            return storedName;
        } catch (IOException exception) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Could not store CV file", exception);
        }
    }

    public Resource load(String storedName) {
        if (storedName == null || !storedName.matches(
                "[0-9a-fA-F-]{36}\\.(pdf|doc|docx)")) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "CV file not found");
        }
        Path file = storageDirectory.resolve(storedName).normalize();
        if (!file.startsWith(storageDirectory) || !Files.isRegularFile(file)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "CV file not found");
        }
        return new FileSystemResource(file);
    }

    private boolean hasValidSignature(String extension, byte[] signature) {
        return switch (extension) {
            case "pdf" -> signature.length >= 5
                    && signature[0] == '%' && signature[1] == 'P' && signature[2] == 'D'
                    && signature[3] == 'F' && signature[4] == '-';
            case "doc" -> signature.length >= 8
                    && (signature[0] & 0xff) == 0xd0 && (signature[1] & 0xff) == 0xcf
                    && (signature[2] & 0xff) == 0x11 && (signature[3] & 0xff) == 0xe0
                    && (signature[4] & 0xff) == 0xa1 && (signature[5] & 0xff) == 0xb1
                    && (signature[6] & 0xff) == 0x1a && (signature[7] & 0xff) == 0xe1;
            case "docx" -> signature.length >= 4
                    && signature[0] == 'P' && signature[1] == 'K'
                    && signature[2] == 3 && signature[3] == 4;
            default -> false;
        };
    }
}
