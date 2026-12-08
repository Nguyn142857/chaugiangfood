package com.example.chaugiangfoodbackend.module.recruitment.service;

import com.example.chaugiangfoodbackend.entity.ApplicationStatus;
import com.example.chaugiangfoodbackend.entity.Recruitment;
import com.example.chaugiangfoodbackend.entity.RecruitmentApplication;
import com.example.chaugiangfoodbackend.entity.RecruitmentStatus;
import com.example.chaugiangfoodbackend.module.recruitment.dto.ApplicationRequest;
import com.example.chaugiangfoodbackend.repository.RecruitmentApplicationRepository;
import com.example.chaugiangfoodbackend.repository.RecruitmentRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
public class RecruitmentService {
    private final RecruitmentRepository recruitmentRepository;
    private final RecruitmentApplicationRepository applicationRepository;
    private final ApplicationCvStorageService cvStorageService;

    public RecruitmentService(RecruitmentRepository recruitmentRepository,
                              RecruitmentApplicationRepository applicationRepository,
                              ApplicationCvStorageService cvStorageService) {
        this.recruitmentRepository = recruitmentRepository;
        this.applicationRepository = applicationRepository;
        this.cvStorageService = cvStorageService;
    }

    @Transactional(readOnly = true)
    public List<Recruitment> getOpenRecruitments() {
        return recruitmentRepository.findByStatusOrderByDeadlineAsc(RecruitmentStatus.OPEN);
    }

    @Transactional
    public RecruitmentApplication apply(Long recruitmentId, ApplicationRequest request) {
        ensureOpenRecruitment(recruitmentId);
        RecruitmentApplication application = new RecruitmentApplication();
        application.setRecruitmentId(recruitmentId);
        application.setFullName(request.fullName());
        application.setEmail(request.email());
        application.setPhone(request.phone());
        application.setCoverLetter(request.coverLetter());
        application.setCvUrl(request.cvUrl());
        application.setStatus(ApplicationStatus.NEW);
        return applicationRepository.save(application);
    }

    @Transactional
    public RecruitmentApplication applyWithCv(Long recruitmentId, ApplicationRequest request, MultipartFile cv) {
        ensureOpenRecruitment(recruitmentId);
        RecruitmentApplication application = new RecruitmentApplication();
        application.setRecruitmentId(recruitmentId);
        application.setFullName(request.fullName());
        application.setEmail(request.email());
        application.setPhone(request.phone());
        application.setCoverLetter(request.coverLetter());
        application.setCvUrl(cvStorageService.store(cv));
        application.setStatus(ApplicationStatus.NEW);
        return applicationRepository.save(application);
    }

    private void ensureOpenRecruitment(Long recruitmentId) {
        recruitmentRepository.findByIdAndStatus(recruitmentId, RecruitmentStatus.OPEN)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Open recruitment not found"));
    }
}
