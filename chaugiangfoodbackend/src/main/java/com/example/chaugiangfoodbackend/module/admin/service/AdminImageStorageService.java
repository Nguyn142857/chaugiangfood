package com.example.chaugiangfoodbackend.module.admin.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

@Service
public class AdminImageStorageService {
    private static final long MAX_IMAGE_SIZE = 10 * 1024 * 1024;
    private static final Set<String> ALLOWED_TYPES = Set.of(
            "image/jpeg", "image/png", "image/webp", "image/gif"
    );
    private static final Set<String> ALLOWED_FOLDERS = Set.of(
            "news", "products", "categories", "certifications"
    );

    private final Path uploadDirectory;

    public AdminImageStorageService(@Value("${app.upload.dir}") String uploadDirectory) {
        this.uploadDirectory = Path.of(uploadDirectory).toAbsolutePath().normalize();
    }

    public String store(MultipartFile file, String folder) {
        if (file == null || file.isEmpty() || file.getSize() > MAX_IMAGE_SIZE) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Kích thước ảnh phải từ 1 byte đến 10 MB");
        }
        String contentType = file.getContentType();
        if (contentType == null || !ALLOWED_TYPES.contains(contentType.toLowerCase(Locale.ROOT))) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Chỉ hỗ trợ ảnh JPG, PNG, WEBP hoặc GIF");
        }

        String normalizedFolder = folder == null ? "news" : folder.toLowerCase(Locale.ROOT);
        if (!ALLOWED_FOLDERS.contains(normalizedFolder)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Thư mục ảnh không hợp lệ");
        }

        String extension = switch (contentType.toLowerCase(Locale.ROOT)) {
            case "image/png" -> ".png";
            case "image/webp" -> ".webp";
            case "image/gif" -> ".gif";
            default -> ".jpg";
        };

        try {
            Path targetDirectory = uploadDirectory.resolve(normalizedFolder);
            Files.createDirectories(targetDirectory);
            String fileName = UUID.randomUUID() + extension;
            Files.copy(file.getInputStream(), targetDirectory.resolve(fileName), StandardCopyOption.REPLACE_EXISTING);
            return "/uploads/" + normalizedFolder + "/" + fileName;
        } catch (IOException exception) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Không thể lưu ảnh", exception);
        }
    }
}
