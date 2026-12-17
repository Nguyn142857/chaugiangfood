package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsEventType;
import com.example.chaugiangfoodbackend.entity.NewsStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface NewsRepository extends JpaRepository<News, Long> {
    Page<News> findByStatusAndDeletedAtIsNullAndEventTypeOrderByPublishedAtDesc(
            NewsStatus status, NewsEventType eventType, Pageable pageable);
    Page<News> findByDeletedAtIsNullOrderByCreatedAtDesc(Pageable pageable);
    Optional<News> findBySlugAndStatusAndDeletedAtIsNull(String slug, NewsStatus status);
    boolean existsBySlugAndDeletedAtIsNull(String slug);
    boolean existsBySlugAndIdNotAndDeletedAtIsNull(String slug, Long id);
    long countByStatusAndDeletedAtIsNull(NewsStatus status);
    List<News> findByStatusAndDeletedAtIsNull(NewsStatus status);
}
