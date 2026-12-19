package com.example.chaugiangfoodbackend.module.certification.controller;

import com.example.chaugiangfoodbackend.module.certification.dto.CertificationRequest;
import com.example.chaugiangfoodbackend.module.certification.dto.CertificationResponse;
import com.example.chaugiangfoodbackend.module.certification.service.CertificationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/** Thư viện chứng nhận trong trang admin (yêu cầu đăng nhập admin, xem SecurityConfig). */
@RestController
@RequestMapping("/api/admin/certifications")
public class CertificationController {
    private final CertificationService certificationService;

    public CertificationController(CertificationService certificationService) {
        this.certificationService = certificationService;
    }

    @GetMapping
    public List<CertificationResponse> list() {
        return certificationService.list();
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public CertificationResponse create(@Valid @RequestBody CertificationRequest request) {
        return certificationService.create(request);
    }

    @PutMapping("/{id}")
    public CertificationResponse update(@PathVariable Long id, @Valid @RequestBody CertificationRequest request) {
        return certificationService.update(id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        certificationService.delete(id);
    }
}
