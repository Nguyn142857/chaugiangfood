package com.example.chaugiangfoodbackend.module.packaging.service;

import com.example.chaugiangfoodbackend.entity.PackagingMaterial;
import com.example.chaugiangfoodbackend.entity.PackagingStyle;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingNodeRequest;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingNodeResponse;
import com.example.chaugiangfoodbackend.repository.PackagingKindRepository;
import com.example.chaugiangfoodbackend.repository.PackagingMaterialRepository;
import com.example.chaugiangfoodbackend.repository.PackagingStyleRepository;
import com.example.chaugiangfoodbackend.repository.PackagingTypeRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Hai cấp giữa của bao bì: Loại vỏ > <b>Chất liệu</b> > <b>Kiểu</b> > dung tích (loại bao bì).
 * Mã và mục cha không đổi được sau khi tạo (loại bao bì lưu theo mã); không xóa được mục đang được dùng.
 */
@Service
public class PackagingNodeService {
    private final PackagingKindRepository kindRepository;
    private final PackagingMaterialRepository materialRepository;
    private final PackagingStyleRepository styleRepository;
    private final PackagingTypeRepository typeRepository;

    public PackagingNodeService(PackagingKindRepository kindRepository,
                                PackagingMaterialRepository materialRepository,
                                PackagingStyleRepository styleRepository,
                                PackagingTypeRepository typeRepository) {
        this.kindRepository = kindRepository;
        this.materialRepository = materialRepository;
        this.styleRepository = styleRepository;
        this.typeRepository = typeRepository;
    }

    // ---- Chất liệu ----------------------------------------------------------

    @Transactional(readOnly = true)
    public List<PackagingNodeResponse> listMaterials() {
        Map<String, Long> styleCounts = new HashMap<>();
        styleRepository.findAll().forEach(style -> styleCounts.merge(style.getMaterialCode(), 1L, Long::sum));
        Map<String, Long> typeCounts = toMap(typeRepository.countGroupByMaterial());
        return materialRepository.findAllByOrderBySortOrderAscIdAsc().stream()
                .map(material -> PackagingNodeResponse.from(material,
                        styleCounts.getOrDefault(material.getCode(), 0L),
                        typeCounts.getOrDefault(material.getCode(), 0L)))
                .toList();
    }

    @Transactional
    public PackagingNodeResponse createMaterial(PackagingNodeRequest request) {
        if (materialRepository.existsByCode(request.code())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mã chất liệu đã tồn tại");
        }
        if (!kindRepository.existsByCode(request.parentCode())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unknown packaging kind: " + request.parentCode());
        }
        PackagingMaterial material = new PackagingMaterial();
        material.setCode(request.code());
        material.setKindCode(request.parentCode());
        applyNames(material, request);
        return PackagingNodeResponse.from(materialRepository.save(material), 0, 0);
    }

    /** Cập nhật tên / thứ tự; mã và loại vỏ giữ nguyên. */
    @Transactional
    public PackagingNodeResponse updateMaterial(Long id, PackagingNodeRequest request) {
        PackagingMaterial material = materialRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Packaging material not found"));
        applyNames(material, request);
        PackagingMaterial saved = materialRepository.save(material);
        return PackagingNodeResponse.from(saved, styleRepository.countByMaterialCode(saved.getCode()),
                typeRepository.countByMaterial(saved.getCode()));
    }

    @Transactional
    public void deleteMaterial(Long id) {
        PackagingMaterial material = materialRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Packaging material not found"));
        long styles = styleRepository.countByMaterialCode(material.getCode());
        long types = typeRepository.countByMaterial(material.getCode());
        if (styles > 0 || types > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Chất liệu đang có " + styles + " kiểu và "
                    + types + " loại bao bì, hãy xóa các mục đó trước");
        }
        materialRepository.delete(material);
    }

    // ---- Kiểu ---------------------------------------------------------------

    @Transactional(readOnly = true)
    public List<PackagingNodeResponse> listStyles() {
        Map<String, Long> typeCounts = toMap(typeRepository.countGroupByStyle());
        return styleRepository.findAllByOrderBySortOrderAscIdAsc().stream()
                .map(style -> PackagingNodeResponse.from(style, typeCounts.getOrDefault(style.getCode(), 0L)))
                .toList();
    }

    @Transactional
    public PackagingNodeResponse createStyle(PackagingNodeRequest request) {
        if (styleRepository.existsByCode(request.code())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mã kiểu đã tồn tại");
        }
        if (!materialRepository.existsByCode(request.parentCode())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Unknown packaging material: " + request.parentCode());
        }
        PackagingStyle style = new PackagingStyle();
        style.setCode(request.code());
        style.setMaterialCode(request.parentCode());
        applyNames(style, request);
        return PackagingNodeResponse.from(styleRepository.save(style), 0);
    }

    /** Cập nhật tên / thứ tự; mã và chất liệu giữ nguyên. */
    @Transactional
    public PackagingNodeResponse updateStyle(Long id, PackagingNodeRequest request) {
        PackagingStyle style = styleRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Packaging style not found"));
        applyNames(style, request);
        PackagingStyle saved = styleRepository.save(style);
        return PackagingNodeResponse.from(saved, typeRepository.countByStyle(saved.getCode()));
    }

    @Transactional
    public void deleteStyle(Long id) {
        PackagingStyle style = styleRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Packaging style not found"));
        long types = typeRepository.countByStyle(style.getCode());
        if (types > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Kiểu đang được " + types + " loại bao bì dùng, hãy đổi hoặc xóa các loại bao bì đó trước");
        }
        styleRepository.delete(style);
    }

    private static void applyNames(PackagingMaterial material, PackagingNodeRequest request) {
        material.setName(request.name().trim());
        material.setNameEn(blankToNull(request.nameEn()));
        material.setNameZh(blankToNull(request.nameZh()));
        material.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
    }

    private static void applyNames(PackagingStyle style, PackagingNodeRequest request) {
        style.setName(request.name().trim());
        style.setNameEn(blankToNull(request.nameEn()));
        style.setNameZh(blankToNull(request.nameZh()));
        style.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
    }

    private static Map<String, Long> toMap(List<Object[]> rows) {
        Map<String, Long> map = new HashMap<>();
        for (Object[] row : rows) map.put((String) row[0], (Long) row[1]);
        return map;
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
