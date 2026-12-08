package com.example.chaugiangfoodbackend.module.news.service;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsEventType;
import com.example.chaugiangfoodbackend.entity.NewsStatus;
import com.example.chaugiangfoodbackend.repository.NewsRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class NewsService {
    private final NewsRepository newsRepository;

    public NewsService(NewsRepository newsRepository) {
        this.newsRepository = newsRepository;
    }

    @Transactional(readOnly = true)
    public Page<News> getPublished(NewsEventType type, Pageable pageable) {
        return newsRepository.findByStatusAndDeletedAtIsNullAndEventTypeOrderByPublishedAtDesc(
                NewsStatus.PUBLISHED, type, pageable);
    }

    @Transactional(readOnly = true)
    public News getPublishedBySlug(String slug) {
        return newsRepository.findBySlugAndStatusAndDeletedAtIsNull(slug, NewsStatus.PUBLISHED)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "News article not found"));
    }
}
