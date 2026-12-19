package com.example.chaugiangfoodbackend.module.newstype.service;

import com.example.chaugiangfoodbackend.entity.NewsContentType;
import com.example.chaugiangfoodbackend.module.newstype.dto.NewsContentTypeRequest;
import com.example.chaugiangfoodbackend.module.newstype.dto.NewsContentTypeResponse;
import com.example.chaugiangfoodbackend.repository.NewsContentTypeRepository;
import com.example.chaugiangfoodbackend.repository.NewsRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Loại nội dung bài viết (bảng news_content_types). Bài viết lưu mã trong news.event_type,
 * nên mã không đổi được sau khi tạo và không xóa được loại đang có bài viết (kể cả bài nháp, lưu trữ).
 * Đổi đường dẫn thì link cũ vẫn mở được, vì trang chi tiết tìm bài theo slug bài viết.
 */
@Service
public class NewsContentTypeService {
    private final NewsContentTypeRepository repository;
    private final NewsRepository newsRepository;

    public NewsContentTypeService(NewsContentTypeRepository repository, NewsRepository newsRepository) {
        this.repository = repository;
        this.newsRepository = newsRepository;
    }

    @Transactional(readOnly = true)
    public List<NewsContentTypeResponse> list() {
        Map<String, Long> counts = new HashMap<>();
        for (Object[] row : newsRepository.countByEventType()) {
            counts.put((String) row[0], (Long) row[1]);
        }
        return repository.findAllByOrderBySortOrderAscIdAsc().stream()
                .map(type -> NewsContentTypeResponse.from(type, counts.getOrDefault(type.getCode(), 0L)))
                .toList();
    }

    @Transactional
    public NewsContentTypeResponse create(NewsContentTypeRequest request) {
        if (repository.existsByCode(request.code())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mã loại nội dung đã tồn tại");
        }
        if (repository.existsByUrlSlug(request.urlSlug())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Đường dẫn đã được loại nội dung khác dùng");
        }
        NewsContentType type = new NewsContentType();
        type.setCode(request.code());
        apply(type, request);
        return NewsContentTypeResponse.from(repository.save(type), 0);
    }

    @Transactional
    public NewsContentTypeResponse update(Long id, NewsContentTypeRequest request) {
        NewsContentType type = getById(id);
        if (repository.existsByUrlSlugAndIdNot(request.urlSlug(), id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Đường dẫn đã được loại nội dung khác dùng");
        }
        apply(type, request);
        NewsContentType saved = repository.save(type);
        return NewsContentTypeResponse.from(saved, newsRepository.countByEventTypeCode(saved.getCode()));
    }

    @Transactional
    public void delete(Long id) {
        NewsContentType type = getById(id);
        long used = newsRepository.countByEventTypeCode(type.getCode());
        if (used > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Loại nội dung đang có " + used + " bài viết, hãy đổi loại của các bài đó trước");
        }
        if (repository.count() <= 1) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Cần giữ lại ít nhất một loại nội dung");
        }
        repository.delete(type);
    }

    private NewsContentType getById(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "News content type not found"));
    }

    private void apply(NewsContentType type, NewsContentTypeRequest request) {
        type.setUrlSlug(request.urlSlug());
        type.setName(request.name().trim());
        type.setNameEn(blankToNull(request.nameEn()));
        type.setNameZh(blankToNull(request.nameZh()));
        type.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
