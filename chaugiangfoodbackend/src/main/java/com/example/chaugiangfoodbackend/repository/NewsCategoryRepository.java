package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.NewsCategory;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface NewsCategoryRepository extends JpaRepository<NewsCategory, Long> {
    List<NewsCategory> findAllByOrderBySortOrderAscIdAsc();
    List<NewsCategory> findByActiveTrueOrderBySortOrderAscIdAsc();
    Optional<NewsCategory> findBySlugAndActiveTrue(String slug);
    boolean existsBySlug(String slug);
    boolean existsBySlugAndIdNot(String slug, Long id);
}
