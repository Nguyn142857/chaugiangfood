package com.example.chaugiangfoodbackend.module.packaging.service;

import com.example.chaugiangfoodbackend.entity.PackagingKind;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingKindRequest;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingKindResponse;
import com.example.chaugiangfoodbackend.repository.PackagingKindRepository;
import com.example.chaugiangfoodbackend.repository.PackagingTypeRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Loại vỏ (bảng packaging_kinds). Loại bao bì lưu mã trong packaging_types.kind,
 * nên mã không đổi được sau khi tạo và không xóa được loại vỏ đang có loại bao bì dùng.
 */
@Service
public class PackagingKindService {
    private final PackagingKindRepository repository;
    private final PackagingTypeRepository packagingTypeRepository;

    public PackagingKindService(PackagingKindRepository repository, PackagingTypeRepository packagingTypeRepository) {
        this.repository = repository;
        this.packagingTypeRepository = packagingTypeRepository;
    }

    @Transactional(readOnly = true)
    public List<PackagingKindResponse> list() {
        Map<String, Long> counts = new HashMap<>();
        for (Object[] row : packagingTypeRepository.countGroupByKind()) {
            counts.put((String) row[0], (Long) row[1]);
        }
        return repository.findAllByOrderBySortOrderAscIdAsc().stream()
                .map(kind -> PackagingKindResponse.from(kind, counts.getOrDefault(kind.getCode(), 0L)))
                .toList();
    }

    @Transactional
    public PackagingKindResponse create(PackagingKindRequest request) {
        if (repository.existsByCode(request.code())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mã loại vỏ đã tồn tại");
        }
        PackagingKind kind = new PackagingKind();
        kind.setCode(request.code());
        apply(kind, request);
        return PackagingKindResponse.from(repository.save(kind), 0);
    }

    /** Cập nhật tên / đơn vị / thứ tự; mã giữ nguyên vì loại bao bì đang tham chiếu theo mã. */
    @Transactional
    public PackagingKindResponse update(Long id, PackagingKindRequest request) {
        PackagingKind kind = getById(id);
        apply(kind, request);
        PackagingKind saved = repository.save(kind);
        return PackagingKindResponse.from(saved, packagingTypeRepository.countByKind(saved.getCode()));
    }

    @Transactional
    public void delete(Long id) {
        PackagingKind kind = getById(id);
        long used = packagingTypeRepository.countByKind(kind.getCode());
        if (used > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Loại vỏ đang được " + used + " loại bao bì dùng, hãy đổi hoặc xóa các loại bao bì đó trước");
        }
        repository.delete(kind);
    }

    private PackagingKind getById(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Packaging kind not found"));
    }

    private void apply(PackagingKind kind, PackagingKindRequest request) {
        kind.setName(request.name().trim());
        kind.setNameEn(blankToNull(request.nameEn()));
        kind.setNameZh(blankToNull(request.nameZh()));
        kind.setUnit(request.unit().trim());
        kind.setUnitEn(blankToNull(request.unitEn()));
        kind.setUnitZh(blankToNull(request.unitZh()));
        kind.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
