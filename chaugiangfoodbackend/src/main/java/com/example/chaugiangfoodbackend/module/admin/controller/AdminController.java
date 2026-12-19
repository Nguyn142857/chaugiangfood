package com.example.chaugiangfoodbackend.module.admin.controller;

import com.example.chaugiangfoodbackend.common.PageResponse;
import com.example.chaugiangfoodbackend.module.admin.dto.*;
import com.example.chaugiangfoodbackend.module.admin.service.AdminManagementService;
import com.example.chaugiangfoodbackend.module.admin.service.AdminImageStorageService;
import com.example.chaugiangfoodbackend.module.recruitment.service.ApplicationCvStorageService;
import jakarta.validation.Valid;
import org.springframework.core.io.Resource;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    private final AdminManagementService adminService;
    private final ApplicationCvStorageService cvStorageService;
    private final AdminImageStorageService imageStorageService;

    public AdminController(AdminManagementService adminService,
                           ApplicationCvStorageService cvStorageService,
                           AdminImageStorageService imageStorageService) {
        this.adminService = adminService;
        this.cvStorageService = cvStorageService;
        this.imageStorageService = imageStorageService;
    }

    @PostMapping(value = "/uploads", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Map<String, String> uploadImage(@RequestParam("file") MultipartFile file,
                                           @RequestParam(defaultValue = "news") String folder) {
        return Map.of("url", imageStorageService.store(file, folder));
    }

    @GetMapping("/reports")
    public AdminReportResponse getReport() {
        return adminService.getReport();
    }

    @GetMapping("/product-categories")
    public List<AdminCategoryResponse> getProductCategories() {
        return adminService.getProductCategories().stream().map(AdminCategoryResponse::from).toList();
    }

    @PostMapping("/product-categories")
    @ResponseStatus(HttpStatus.CREATED)
    public AdminCategoryResponse createProductCategory(@Valid @RequestBody CategoryRequest request) {
        return AdminCategoryResponse.from(adminService.createProductCategory(request));
    }

    @PutMapping("/product-categories/{id}")
    public AdminCategoryResponse updateProductCategory(
            @PathVariable Long id, @Valid @RequestBody CategoryRequest request) {
        return AdminCategoryResponse.from(adminService.updateProductCategory(id, request));
    }

    @DeleteMapping("/product-categories/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteProductCategory(@PathVariable Long id) {
        adminService.deleteProductCategory(id);
    }

    @GetMapping("/news-categories")
    public List<AdminCategoryResponse> getNewsCategories() {
        return adminService.getNewsCategories().stream().map(AdminCategoryResponse::from).toList();
    }

    @PostMapping("/news-categories")
    @ResponseStatus(HttpStatus.CREATED)
    public AdminCategoryResponse createNewsCategory(@Valid @RequestBody CategoryRequest request) {
        return AdminCategoryResponse.from(adminService.createNewsCategory(request));
    }

    @PutMapping("/news-categories/{id}")
    public AdminCategoryResponse updateNewsCategory(
            @PathVariable Long id, @Valid @RequestBody CategoryRequest request) {
        return AdminCategoryResponse.from(adminService.updateNewsCategory(id, request));
    }

    @DeleteMapping("/news-categories/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteNewsCategory(@PathVariable Long id) {
        adminService.deleteNewsCategory(id);
    }

    @GetMapping("/news")
    public PageResponse<AdminNewsResponse> getNews(@RequestParam(defaultValue = "0") int page,
                                                   @RequestParam(defaultValue = "100") int size) {
        validatePage(page, size);
        return PageResponse.from(adminService.getNews(page(page, size)), AdminNewsResponse::from);
    }

    @GetMapping("/news/slug/{slug}")
    public AdminNewsResponse getNewsBySlug(@PathVariable String slug) {
        return AdminNewsResponse.from(adminService.getNewsBySlug(slug));
    }

    @PostMapping("/news")
    @ResponseStatus(HttpStatus.CREATED)
    public AdminNewsResponse createNews(@Valid @RequestBody AdminNewsRequest request) {
        return AdminNewsResponse.from(adminService.createNews(request));
    }

    @PutMapping("/news/{id}")
    public AdminNewsResponse updateNews(@PathVariable Long id, @Valid @RequestBody AdminNewsRequest request) {
        return AdminNewsResponse.from(adminService.updateNews(id, request));
    }

    @DeleteMapping("/news/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteNews(@PathVariable Long id) {
        adminService.deleteNews(id);
    }

    @GetMapping("/recruitments")
    public PageResponse<AdminRecruitmentResponse> getRecruitments(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size) {
        validatePage(page, size);
        return PageResponse.from(adminService.getRecruitments(page(page, size)), AdminRecruitmentResponse::from);
    }

    @PostMapping("/recruitments")
    @ResponseStatus(HttpStatus.CREATED)
    public AdminRecruitmentResponse createRecruitment(@Valid @RequestBody AdminRecruitmentRequest request) {
        return AdminRecruitmentResponse.from(adminService.createRecruitment(request));
    }

    @PutMapping("/recruitments/{id}")
    public AdminRecruitmentResponse updateRecruitment(
            @PathVariable Long id, @Valid @RequestBody AdminRecruitmentRequest request) {
        return AdminRecruitmentResponse.from(adminService.updateRecruitment(id, request));
    }

    @DeleteMapping("/recruitments/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteRecruitment(@PathVariable Long id) {
        adminService.closeRecruitment(id);
    }

    @GetMapping("/applications")
    public PageResponse<AdminApplicationResponse> getApplications(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size) {
        validatePage(page, size);
        return PageResponse.from(adminService.getApplications(page(page, size)), AdminApplicationResponse::from);
    }

    @PatchMapping("/applications/{id}")
    public AdminApplicationResponse reviewApplication(
            @PathVariable Long id, @Valid @RequestBody ApplicationReviewRequest request) {
        return AdminApplicationResponse.from(adminService.reviewApplication(id, request));
    }

    @GetMapping("/applications/{id}/cv")
    public ResponseEntity<Resource> getApplicationCv(@PathVariable Long id) {
        var application = adminService.getApplication(id);
        String storedName = application.getCvUrl();
        Resource resource = cvStorageService.load(storedName);
        MediaType contentType = storedName.endsWith(".pdf")
                ? MediaType.APPLICATION_PDF : MediaType.APPLICATION_OCTET_STREAM;
        return ResponseEntity.ok()
                .contentType(contentType)
                .cacheControl(CacheControl.noStore())
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        ContentDisposition.attachment().filename("application-cv." + extension(storedName)).build()
                                .toString())
                .body(resource);
    }

    @GetMapping("/contacts")
    public PageResponse<AdminCustomerResponse> getContacts(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "100") int size) {
        validatePage(page, size);
        return PageResponse.from(adminService.getContacts(page(page, size)), AdminCustomerResponse::from);
    }

    @PatchMapping("/contacts/{id}")
    public AdminCustomerResponse reviewContact(
            @PathVariable Long id, @Valid @RequestBody ContactReviewRequest request) {
        return AdminCustomerResponse.from(adminService.reviewContact(id, request));
    }

    private PageRequest page(int page, int size) {
        return PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "id"));
    }

    private void validatePage(int page, int size) {
        if (page < 0 || size < 1 || size > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Page must be non-negative and size 1-100");
        }
    }

    private String extension(String storedName) {
        int dot = storedName.lastIndexOf('.');
        return dot >= 0 ? storedName.substring(dot + 1) : "bin";
    }
}
