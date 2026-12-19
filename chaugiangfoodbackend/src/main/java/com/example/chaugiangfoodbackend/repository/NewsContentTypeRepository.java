package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.NewsContentType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface NewsContentTypeRepository extends JpaRepository<NewsContentType, Long> {
    List<NewsContentType> findAllByOrderBySortOrderAscIdAsc();

    boolean existsByCode(String code);

    boolean existsByUrlSlug(String urlSlug);

    boolean existsByUrlSlugAndIdNot(String urlSlug, Long id);
}
