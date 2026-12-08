package com.example.chaugiangfoodbackend.module.admin.service;

import com.example.chaugiangfoodbackend.entity.*;
import com.example.chaugiangfoodbackend.module.admin.dto.*;
import com.example.chaugiangfoodbackend.repository.*;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.Map;
import java.util.TreeMap;

@Service
public class AdminManagementService {
    private final ProductsRepository productsRepository;
    private final NewsRepository newsRepository;
    private final RecruitmentRepository recruitmentRepository;
    private final RecruitmentApplicationRepository applicationRepository;
    private final CustomerRepository customerRepository;

    public AdminManagementService(ProductsRepository productsRepository, NewsRepository newsRepository,
                                  RecruitmentRepository recruitmentRepository,
                                  RecruitmentApplicationRepository applicationRepository,
                                  CustomerRepository customerRepository) {
        this.productsRepository = productsRepository;
        this.newsRepository = newsRepository;
        this.recruitmentRepository = recruitmentRepository;
        this.applicationRepository = applicationRepository;
        this.customerRepository = customerRepository;
    }

    @Transactional(readOnly = true)
    public Page<News> getNews(Pageable pageable) {
        return newsRepository.findByDeletedAtIsNullOrderByCreatedAtDesc(pageable);
    }

    @Transactional
    public News createNews(AdminNewsRequest request) {
        if (newsRepository.existsBySlugAndDeletedAtIsNull(request.slug())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Slug already exists");
        }
        News news = new News();
        applyNews(news, request);
        return newsRepository.save(news);
    }

    @Transactional
    public News updateNews(Long id, AdminNewsRequest request) {
        News news = newsRepository.findById(id)
                .filter(item -> item.getDeletedAt() == null)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Article not found"));
        if (newsRepository.existsBySlugAndIdNotAndDeletedAtIsNull(request.slug(), id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Slug already exists");
        }
        applyNews(news, request);
        return newsRepository.save(news);
    }

    @Transactional
    public void deleteNews(Long id) {
        News news = newsRepository.findById(id)
                .filter(item -> item.getDeletedAt() == null)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Article not found"));
        news.setDeletedAt(LocalDateTime.now());
        news.setStatus(NewsStatus.ARCHIVED);
        newsRepository.save(news);
    }

    @Transactional(readOnly = true)
    public Page<Recruitment> getRecruitments(Pageable pageable) {
        return recruitmentRepository.findAllByOrderByCreatedAtDesc(pageable);
    }

    @Transactional
    public Recruitment createRecruitment(AdminRecruitmentRequest request) {
        if (recruitmentRepository.existsByPositionCode(request.positionCode())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Position code already exists");
        }
        Recruitment recruitment = new Recruitment();
        applyRecruitment(recruitment, request);
        return recruitmentRepository.save(recruitment);
    }

    @Transactional
    public Recruitment updateRecruitment(Long id, AdminRecruitmentRequest request) {
        Recruitment recruitment = recruitmentRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Position not found"));
        if (recruitmentRepository.existsByPositionCodeAndIdNot(request.positionCode(), id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Position code already exists");
        }
        applyRecruitment(recruitment, request);
        return recruitmentRepository.save(recruitment);
    }

    @Transactional
    public void closeRecruitment(Long id) {
        Recruitment recruitment = recruitmentRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Position not found"));
        recruitment.setStatus(RecruitmentStatus.CLOSED);
        recruitmentRepository.save(recruitment);
    }

    @Transactional(readOnly = true)
    public Page<RecruitmentApplication> getApplications(Pageable pageable) {
        return applicationRepository.findAllByOrderByAppliedAtDesc(pageable);
    }

    @Transactional(readOnly = true)
    public RecruitmentApplication getApplication(Long id) {
        return applicationRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Application not found"));
    }

    @Transactional
    public RecruitmentApplication reviewApplication(Long id, ApplicationReviewRequest request) {
        RecruitmentApplication application = getApplication(id);
        application.setStatus(request.status());
        application.setInternalNote(request.internalNote());
        application.setReviewedAt(LocalDateTime.now());
        return applicationRepository.save(application);
    }

    @Transactional(readOnly = true)
    public Page<Customer> getContacts(Pageable pageable) {
        return customerRepository.findAllByOrderBySentAtDesc(pageable);
    }

    @Transactional
    public Customer reviewContact(Long id, ContactReviewRequest request) {
        Customer customer = customerRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contact not found"));
        customer.setStatus(request.status());
        customer.setResponseNote(request.responseNote());
        customer.setRespondedAt(request.status() == CustomerStatus.ANSWERED
                ? LocalDateTime.now() : null);
        return customerRepository.save(customer);
    }

    @Transactional(readOnly = true)
    public AdminReportResponse getReport() {
        LocalDateTime now = LocalDateTime.now();
        LocalDateTime thirtyDaysAgo = now.minusDays(30);
        YearMonth currentMonth = YearMonth.from(now);
        YearMonth firstMonth = currentMonth.minusMonths(5);
        LocalDateTime since = firstMonth.atDay(1).atStartOfDay();
        Map<YearMonth, long[]> activity = new TreeMap<>();

        for (int index = 0; index < 6; index++) {
            activity.put(firstMonth.plusMonths(index), new long[2]);
        }
        addMonthlyCounts(applicationRepository.countMonthlyApplications(since), activity, 0);
        addMonthlyCounts(customerRepository.countMonthlyContacts(since), activity, 1);

        return new AdminReportResponse(
                productsRepository.countByDeletedAtIsNull(),
                productsRepository.countByStatusAndDeletedAtIsNull(ProductStatus.ACTIVE),
                newsRepository.countByStatusAndDeletedAtIsNull(NewsStatus.PUBLISHED),
                recruitmentRepository.countByStatus(RecruitmentStatus.OPEN),
                applicationRepository.countByStatus(ApplicationStatus.NEW),
                customerRepository.countByStatus(CustomerStatus.UNANSWERED),
                applicationRepository.countByAppliedAtAfter(thirtyDaysAgo),
                customerRepository.countBySentAtAfter(thirtyDaysAgo),
                activity.entrySet().stream()
                        .map(entry -> new AdminReportResponse.MonthlyActivity(
                                entry.getKey().toString(), entry.getValue()[0], entry.getValue()[1]))
                        .toList());
    }

    private void applyNews(News news, AdminNewsRequest request) {
        boolean newlyPublished = request.status() == NewsStatus.PUBLISHED
                && news.getStatus() != NewsStatus.PUBLISHED;
        news.setTitle(request.title());
        news.setTitleEn(request.titleEn());
        news.setSlug(request.slug());
        news.setSummary(request.summary());
        news.setSummaryEn(request.summaryEn());
        news.setContent(request.content());
        news.setContentEn(request.contentEn());
        news.setImageUrl(request.imageUrl());
        news.setVideoUrl(request.videoUrl());
        news.setEventType(request.eventType());
        news.setStatus(request.status());
        news.setFeatured(request.featured());
        if (newlyPublished && news.getPublishedAt() == null) {
            news.setPublishedAt(LocalDateTime.now());
        }
    }

    private void applyRecruitment(Recruitment recruitment, AdminRecruitmentRequest request) {
        if (request.salaryMin() != null && request.salaryMax() != null
                && request.salaryMin().compareTo(request.salaryMax()) > 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Minimum salary cannot exceed maximum salary");
        }
        recruitment.setPositionCode(request.positionCode());
        recruitment.setPositionName(request.positionName());
        recruitment.setPositionNameEn(request.positionNameEn());
        recruitment.setDepartment(request.department());
        recruitment.setLocation(request.location());
        recruitment.setEmploymentType(request.employmentType());
        recruitment.setQuantity(request.quantity());
        recruitment.setRequirements(request.requirements());
        recruitment.setRequirementsEn(request.requirementsEn());
        recruitment.setBenefits(request.benefits());
        recruitment.setBenefitsEn(request.benefitsEn());
        recruitment.setSalaryMin(request.salaryMin());
        recruitment.setSalaryMax(request.salaryMax());
        recruitment.setDeadline(request.deadline());
        recruitment.setStatus(request.status());
    }

    private void addMonthlyCounts(Iterable<Object[]> rows, Map<YearMonth, long[]> activity, int index) {
        for (Object[] row : rows) {
            YearMonth month = YearMonth.parse(String.valueOf(row[0]));
            long[] totals = activity.get(month);
            if (totals != null) {
                totals[index] = ((Number) row[1]).longValue();
            }
        }
    }
}
