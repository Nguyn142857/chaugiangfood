package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

/**
 * Loại nội dung bài viết (Tin tức, Sự kiện, ...). Bài viết lưu mã trong news.event_type;
 * urlSlug là đoạn đường dẫn trang chi tiết: /home/blog/{urlSlug}/{slug bài}.
 */
@Entity
@Table(name = "news_content_types")
@Getter
@Setter
@NoArgsConstructor
public class NewsContentType {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 20, unique = true)
    private String code;

    @Column(name = "url_slug", nullable = false, length = 50, unique = true)
    private String urlSlug;

    @Column(nullable = false, length = 100)
    private String name;

    @Column(name = "name_en", length = 100)
    private String nameEn;

    @Column(name = "name_zh", length = 100)
    private String nameZh;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder = 0;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
}
