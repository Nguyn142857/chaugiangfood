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
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

@Service
public class AdminManagementService {
    private final ProductsRepository productsRepository;
    private final NewsRepository newsRepository;
    private final RecruitmentRepository recruitmentRepository;
    private final RecruitmentApplicationRepository applicationRepository;
    private final ContactRequestRepository contactRequestRepository;
    private final CategoryRepository categoryRepository;
    private final ProductCategoryMappingRepository productCategoryMappingRepository;
    private final NewsContentTypeRepository newsContentTypeRepository;
    private final NewsCategoryRepository newsCategoryRepository;

    public AdminManagementService(ProductsRepository productsRepository, NewsRepository newsRepository,
                                  RecruitmentRepository recruitmentRepository,
                                  RecruitmentApplicationRepository applicationRepository,
                                  ContactRequestRepository contactRequestRepository,
                                  CategoryRepository categoryRepository,
                                  NewsCategoryRepository newsCategoryRepository,
                                  ProductCategoryMappingRepository productCategoryMappingRepository,
                                  NewsContentTypeRepository newsContentTypeRepository) {
        this.productsRepository = productsRepository;
        this.newsRepository = newsRepository;
        this.recruitmentRepository = recruitmentRepository;
        this.applicationRepository = applicationRepository;
        this.contactRequestRepository = contactRequestRepository;
        this.categoryRepository = categoryRepository;
        this.newsCategoryRepository = newsCategoryRepository;
        this.productCategoryMappingRepository = productCategoryMappingRepository;
        this.newsContentTypeRepository = newsContentTypeRepository;
    }

    @Transactional(readOnly = true)
    public List<Category> getProductCategories() {
        return categoryRepository.findAllByOrderBySortOrderAscIdAsc();
    }

    @Transactional
    public Category createProductCategory(CategoryRequest request) {
        ensureCategorySlugAvailable(request.slug(), null);
        Category category = new Category();
        applyCategory(category, request);
        return categoryRepository.save(category);
    }

    @Transactional
    public Category updateProductCategory(Long id, CategoryRequest request) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Category not found"));
        ensureCategorySlugAvailable(request.slug(), id);
        applyCategory(category, request);
        return categoryRepository.save(category);
    }

    @Transactional
    public void deleteProductCategory(Long id) {
        if (!categoryRepository.existsById(id)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Category not found");
        }
        if (productCategoryMappingRepository.existsActiveProductMappingByCategoryId(id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Danh mục này hiện đc đc sử dụng bởi ít nhất 1 sản phẩm đang hoạt động, không thể xóa");
        }
        List<ProductCategoryMapping> mappings = productCategoryMappingRepository.findAllById_CategoryId(id);
        if (!mappings.isEmpty()) {
            productCategoryMappingRepository.deleteAll(mappings);
            productCategoryMappingRepository.flush();
        }
        categoryRepository.deleteById(id);
    }

    @Transactional(readOnly = true)
    public List<NewsCategory> getNewsCategories() {
        return newsCategoryRepository.findAllByOrderBySortOrderAscIdAsc();
    }

    @Transactional
    public NewsCategory createNewsCategory(CategoryRequest request) {
        ensureNewsCategorySlugAvailable(request.slug(), null);
        NewsCategory category = new NewsCategory();
        applyNewsCategory(category, request);
        return newsCategoryRepository.save(category);
    }

    @Transactional
    public NewsCategory updateNewsCategory(Long id, CategoryRequest request) {
        NewsCategory category = newsCategoryRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "News category not found"));
        ensureNewsCategorySlugAvailable(request.slug(), id);
        applyNewsCategory(category, request);
        return newsCategoryRepository.save(category);
    }

    @Transactional
    public void deleteNewsCategory(Long id) {
        if (!newsCategoryRepository.existsById(id)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "News category not found");
        }
        newsCategoryRepository.deleteById(id);
    }

    @Transactional(readOnly = true)
    public Page<News> getNews(Pageable pageable) {
        return newsRepository.findByDeletedAtIsNullOrderByCreatedAtDesc(pageable);
    }

    /** Bài viết (mọi trạng thái, trừ đã xóa) theo slug, cho trang sửa bài /admin/news/{slug}. */
    @Transactional(readOnly = true)
    public News getNewsBySlug(String slug) {
        return newsRepository.findFirstBySlugAndDeletedAtIsNull(slug)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Article not found"));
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
    public Page<ContactRequest> getContacts(Pageable pageable) {
        return contactRequestRepository.findAllByOrderBySentAtDesc(pageable);
    }

    @Transactional
    public ContactRequest reviewContact(Long id, ContactReviewRequest request) {
        ContactRequest contactRequest = contactRequestRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Contact not found"));
        contactRequest.setStatus(request.status());
        contactRequest.setResponseNote(request.responseNote());
        contactRequest.setRespondedAt(request.status() == ContactStatus.ANSWERED
                ? LocalDateTime.now() : null);
        return contactRequestRepository.save(contactRequest);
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
        addMonthlyCounts(contactRequestRepository.countMonthlyContacts(since), activity, 1);

        return new AdminReportResponse(
                productsRepository.countByDeletedAtIsNull(),
                productsRepository.countByStatusAndDeletedAtIsNull(ProductStatus.ACTIVE),
                newsRepository.countByStatusAndDeletedAtIsNull(NewsStatus.PUBLISHED),
                recruitmentRepository.countByStatus(RecruitmentStatus.OPEN),
                applicationRepository.countByStatus(ApplicationStatus.NEW),
                contactRequestRepository.countByStatus(ContactStatus.UNANSWERED),
                applicationRepository.countByAppliedAtAfter(thirtyDaysAgo),
                contactRequestRepository.countBySentAtAfter(thirtyDaysAgo),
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
        news.setTitleZh(request.titleZh());
        news.setSlug(request.slug());
        news.setSummary(request.summary());
        news.setSummaryEn(request.summaryEn());
        news.setSummaryZh(request.summaryZh());
        news.setContent(request.content());
        news.setContentEn(request.contentEn());
        news.setContentZh(request.contentZh());
        news.setSeoTitle(request.seoTitle());
        news.setSeoTitleEn(request.seoTitleEn());
        news.setSeoTitleZh(request.seoTitleZh());
        news.setSeoDescription(request.seoDescription());
        news.setSeoDescriptionEn(request.seoDescriptionEn());
        news.setSeoDescriptionZh(request.seoDescriptionZh());
        news.setImageUrl(request.imageUrl());
        news.setVideoUrl(request.videoUrl());
        if (request.newsCategoryId() != null
                && !newsCategoryRepository.existsById(request.newsCategoryId())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "News category not found");
        }
        news.setNewsCategoryId(request.newsCategoryId());
        if (!newsContentTypeRepository.existsByCode(request.eventType())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unknown content type: " + request.eventType());
        }
        news.setEventType(request.eventType());
        news.setStatus(request.status());
        news.setFeatured(request.featured());
        if (newlyPublished && news.getPublishedAt() == null) {
            news.setPublishedAt(LocalDateTime.now());
        }
    }

    private void ensureCategorySlugAvailable(String slug, Long id) {
        boolean exists = id == null
                ? categoryRepository.existsBySlug(slug)
                : categoryRepository.existsBySlugAndIdNot(slug, id);
        if (exists) throw new ResponseStatusException(HttpStatus.CONFLICT, "Category slug already exists");
    }

    private void applyCategory(Category category, CategoryRequest request) {
        category.setName(request.name());
        category.setNameEn(request.nameEn());
        category.setNameZh(request.nameZh());
        category.setSlug(request.slug());
        category.setDescription(request.description());
        category.setDescriptionEn(request.descriptionEn());
        category.setDescriptionZh(request.descriptionZh());
        category.setImageUrl(request.imageUrl());
        category.setSortOrder(request.sortOrder());
        category.setActive(request.active());
    }

    private void ensureNewsCategorySlugAvailable(String slug, Long id) {
        boolean exists = id == null
                ? newsCategoryRepository.existsBySlug(slug)
                : newsCategoryRepository.existsBySlugAndIdNot(slug, id);
        if (exists) throw new ResponseStatusException(HttpStatus.CONFLICT, "News category slug already exists");
    }

    private void applyNewsCategory(NewsCategory category, CategoryRequest request) {
        category.setName(request.name());
        category.setNameEn(request.nameEn());
        category.setNameZh(request.nameZh());
        category.setSlug(request.slug());
        category.setDescription(request.description());
        category.setDescriptionEn(request.descriptionEn());
        category.setDescriptionZh(request.descriptionZh());
        category.setSortOrder(request.sortOrder());
        category.setActive(request.active());
    }

    private void applyRecruitment(Recruitment recruitment, AdminRecruitmentRequest request) {
        if (request.salaryMin() != null && request.salaryMax() != null
                && request.salaryMin().compareTo(request.salaryMax()) > 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Minimum salary cannot exceed maximum salary");
        }
        recruitment.setPositionCode(request.positionCode());
        recruitment.setPositionName(request.positionName());
        recruitment.setPositionNameEn(request.positionNameEn());
        recruitment.setPositionNameZh(request.positionNameZh());
        recruitment.setDepartment(request.department());
        recruitment.setLocation(request.location());
        recruitment.setEmploymentType(request.employmentType());
        recruitment.setQuantity(request.quantity());
        recruitment.setRequirements(request.requirements());
        recruitment.setRequirementsEn(request.requirementsEn());
        recruitment.setRequirementsZh(request.requirementsZh());
        recruitment.setBenefits(request.benefits());
        recruitment.setBenefitsEn(request.benefitsEn());
        recruitment.setBenefitsZh(request.benefitsZh());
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
