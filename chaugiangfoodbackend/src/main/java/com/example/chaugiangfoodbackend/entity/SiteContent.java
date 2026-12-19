package com.example.chaugiangfoodbackend.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "site_contents", uniqueConstraints = @UniqueConstraint(name = "uq_site_contents_section_key", columnNames = "section_key"))
@Getter
@Setter
@NoArgsConstructor
public class SiteContent {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "section_key", nullable = false, length = 100)
    private String sectionKey;

    private String title;

    @Column(name = "title_en")
    private String titleEn;

    @Column(name = "title_zh")
    private String titleZh;

    @Column(columnDefinition = "TEXT")
    private String subtitle;

    @Column(name = "subtitle_en", columnDefinition = "TEXT")
    private String subtitleEn;

    @Column(name = "subtitle_zh", columnDefinition = "TEXT")
    private String subtitleZh;

    @Column(columnDefinition = "LONGTEXT")
    private String content;

    @Column(name = "content_en", columnDefinition = "LONGTEXT")
    private String contentEn;

    @Column(name = "content_zh", columnDefinition = "LONGTEXT")
    private String contentZh;

    @Column(name = "media_url", length = 500)
    private String mediaUrl;

    @Column(name = "button_text", length = 100)
    private String buttonText;

    @Column(name = "button_text_en", length = 100)
    private String buttonTextEn;

    @Column(name = "button_text_zh", length = 100)
    private String buttonTextZh;

    @Column(name = "button_url", length = 500)
    private String buttonUrl;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder = 0;

    @Column(name = "is_active", nullable = false)
    private Boolean active = true;

    @Column(name = "updated_by")
    private Long updatedBy;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;
}
