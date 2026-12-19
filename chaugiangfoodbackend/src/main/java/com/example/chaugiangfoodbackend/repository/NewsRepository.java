package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface NewsRepository extends JpaRepository<News, Long> {
    Page<News> findByDeletedAtIsNullOrderByCreatedAtDesc(Pageable pageable);

    /** Bài đã xuất bản; type hoặc categoryId để null nghĩa là không lọc theo tiêu chí đó. */
    @Query("""
            select n from News n
            where n.status = :status and n.deletedAt is null
              and (:type is null or n.eventType = :type)
              and (:categoryId is null or n.newsCategoryId = :categoryId)
            """)
    Page<News> findPublished(@Param("status") NewsStatus status, @Param("type") String type,
                             @Param("categoryId") Long categoryId, Pageable pageable);

    /** Số bài đã xuất bản của từng danh mục tin: mỗi dòng là [newsCategoryId, số bài]. */
    @Query("""
            select n.newsCategoryId, count(n) from News n
            where n.status = :status and n.deletedAt is null and n.newsCategoryId is not null
            group by n.newsCategoryId
            """)
    List<Object[]> countPublishedByCategory(@Param("status") NewsStatus status);
    Optional<News> findBySlugAndStatusAndDeletedAtIsNull(String slug, NewsStatus status);
    Optional<News> findFirstBySlugAndDeletedAtIsNull(String slug);
    boolean existsBySlugAndDeletedAtIsNull(String slug);
    boolean existsBySlugAndIdNotAndDeletedAtIsNull(String slug, Long id);
    long countByStatusAndDeletedAtIsNull(NewsStatus status);
    List<News> findByStatusAndDeletedAtIsNull(NewsStatus status);

    /** Số bài chưa xóa theo từng loại nội dung: [eventType, count]. */
    @Query("select n.eventType, count(n) from News n where n.deletedAt is null group by n.eventType")
    List<Object[]> countByEventType();

    @Query("select count(n) from News n where n.deletedAt is null and n.eventType = :code")
    long countByEventTypeCode(@Param("code") String code);
}
