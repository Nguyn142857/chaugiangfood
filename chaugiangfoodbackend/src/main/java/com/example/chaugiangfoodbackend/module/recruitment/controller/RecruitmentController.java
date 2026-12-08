package com.example.chaugiangfoodbackend.module.recruitment.controller;

import com.example.chaugiangfoodbackend.module.recruitment.dto.ApplicationRequest;
import com.example.chaugiangfoodbackend.module.recruitment.dto.RecruitmentResponse;
import com.example.chaugiangfoodbackend.module.recruitment.service.RecruitmentService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/recruitments")
public class RecruitmentController {
    private final RecruitmentService recruitmentService;

    public RecruitmentController(RecruitmentService recruitmentService) {
        this.recruitmentService = recruitmentService;
    }

    @GetMapping
    public List<RecruitmentResponse> getOpenRecruitments() {
        return recruitmentService.getOpenRecruitments().stream().map(RecruitmentResponse::from).toList();
    }

    @PostMapping("/{id}/applications")
    @ResponseStatus(HttpStatus.CREATED)
    public Long apply(@PathVariable Long id, @Valid @RequestBody ApplicationRequest request) {
        return recruitmentService.apply(id, request).getId();
    }
}
