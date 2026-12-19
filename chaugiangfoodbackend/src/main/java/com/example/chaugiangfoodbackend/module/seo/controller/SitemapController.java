package com.example.chaugiangfoodbackend.module.seo.controller;

import com.example.chaugiangfoodbackend.entity.News;
import com.example.chaugiangfoodbackend.entity.NewsContentType;
import com.example.chaugiangfoodbackend.repository.NewsContentTypeRepository;
import com.example.chaugiangfoodbackend.entity.NewsStatus;
import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.entity.Products;
import com.example.chaugiangfoodbackend.repository.NewsRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;

/**
 * Sitemap cho Google: các trang tĩnh, sản phẩm đang bán và bài viết đã xuất bản,
 * kèm liên kết hreflang cho 3 ngôn ngữ (?lang=vi|zh, tiếng Anh là mặc định).
 * Phục vụ tại cả /sitemap.xml và /api/sitemap.xml để dễ cấu hình reverse proxy.
 */
@RestController
public class SitemapController {
    private static final List<String> STATIC_PATHS = List.of(
            "/", "/about", "/who-we-are", "/our-factory", "/company-profile", "/catalog",
            "/products", "/certificate",
            "/service/beverage-products-development", "/service/beverage-packaging-design",
            "/service/beverage-private-label",
            "/home/blog", "/contact", "/recruitment");

    // hreflang -> giá trị tham số ?lang= (chuỗi rỗng = URL mặc định, tiếng Anh)
    private static final Map<String, String> LANGUAGES = Map.of(
            "en", "", "vi", "vi", "zh-CN", "zh");

    private final ProductsRepository productsRepository;
    private final NewsRepository newsRepository;
    private final NewsContentTypeRepository newsContentTypeRepository;
    private final String siteUrl;

    public SitemapController(ProductsRepository productsRepository, NewsRepository newsRepository,
                             NewsContentTypeRepository newsContentTypeRepository,
                             @Value("${app.site-url:https://chaugiangfood.com}") String siteUrl) {
        this.productsRepository = productsRepository;
        this.newsRepository = newsRepository;
        this.newsContentTypeRepository = newsContentTypeRepository;
        this.siteUrl = siteUrl.replaceAll("/+$", "");
    }

    @GetMapping(value = {"/sitemap.xml", "/api/sitemap.xml"}, produces = MediaType.APPLICATION_XML_VALUE)
    @Transactional(readOnly = true)
    public ResponseEntity<String> sitemap() {
        StringBuilder xml = new StringBuilder(8192)
                .append("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n")
                .append("<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\" ")
                .append("xmlns:xhtml=\"http://www.w3.org/1999/xhtml\">\n");

        for (String path : STATIC_PATHS) {
            appendUrl(xml, path, null);
        }
        for (Products product : productsRepository.findByStatusAndDeletedAtIsNull(ProductStatus.ACTIVE)) {
            if (product.getSlug() != null && !product.getSlug().isBlank()) {
                appendUrl(xml, "/products/" + encode(product.getSlug()), product.getUpdatedAt());
            }
        }
        // Đường dẫn theo loại nội dung: /home/blog/{urlSlug}/{slug bài}
        java.util.Map<String, String> typeSlugs = new java.util.HashMap<>();
        for (NewsContentType type : newsContentTypeRepository.findAll()) {
            typeSlugs.put(type.getCode(), type.getUrlSlug());
        }
        for (News news : newsRepository.findByStatusAndDeletedAtIsNull(NewsStatus.PUBLISHED)) {
            if (news.getSlug() != null && !news.getSlug().isBlank()) {
                String category = typeSlugs.getOrDefault(news.getEventType(), "news");
                appendUrl(xml, "/home/blog/" + category + "/" + encode(news.getSlug()), news.getUpdatedAt());
            }
        }

        xml.append("</urlset>\n");
        return ResponseEntity.ok()
                .cacheControl(CacheControl.maxAge(1, TimeUnit.HOURS).cachePublic())
                .contentType(MediaType.APPLICATION_XML)
                .body(xml.toString());
    }

    private void appendUrl(StringBuilder xml, String path, LocalDateTime lastModified) {
        xml.append("  <url>\n    <loc>").append(escape(siteUrl + path)).append("</loc>\n");
        if (lastModified != null) {
            xml.append("    <lastmod>").append(lastModified.format(DateTimeFormatter.ISO_LOCAL_DATE)).append("</lastmod>\n");
        }
        LANGUAGES.forEach((hreflang, param) -> xml
                .append("    <xhtml:link rel=\"alternate\" hreflang=\"").append(hreflang).append("\" href=\"")
                .append(escape(param.isEmpty() ? siteUrl + path : siteUrl + path + "?lang=" + param))
                .append("\"/>\n"));
        xml.append("    <xhtml:link rel=\"alternate\" hreflang=\"x-default\" href=\"")
                .append(escape(siteUrl + path)).append("\"/>\n  </url>\n");
    }

    private static String encode(String slug) {
        return URLEncoder.encode(slug, StandardCharsets.UTF_8).replace("+", "%20");
    }

    private static String escape(String value) {
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&apos;");
    }
}
