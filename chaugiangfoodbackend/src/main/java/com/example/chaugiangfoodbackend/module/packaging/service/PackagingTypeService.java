package com.example.chaugiangfoodbackend.module.packaging.service;

import com.example.chaugiangfoodbackend.entity.PackagingOption;
import com.example.chaugiangfoodbackend.entity.PackagingType;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingTypeRequest;
import com.example.chaugiangfoodbackend.module.packaging.dto.PackagingTypeResponse;
import com.example.chaugiangfoodbackend.entity.PackagingMaterial;
import com.example.chaugiangfoodbackend.entity.PackagingStyle;
import com.example.chaugiangfoodbackend.repository.PackagingMaterialRepository;
import com.example.chaugiangfoodbackend.repository.PackagingStyleRepository;
import com.example.chaugiangfoodbackend.repository.PackagingTypeRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Loại lon / chai (bảng packaging_types). Sản phẩm lưu mã loại bao bì trong products.packaging_type,
 * nên mã không đổi được sau khi tạo và không xóa được loại đang có sản phẩm dùng.
 */
@Service
public class PackagingTypeService {
    private final PackagingTypeRepository packagingTypeRepository;
    private final ProductsRepository productsRepository;
    private final PackagingMaterialRepository materialRepository;
    private final PackagingStyleRepository styleRepository;

    public PackagingTypeService(PackagingTypeRepository packagingTypeRepository,
                                ProductsRepository productsRepository,
                                PackagingMaterialRepository materialRepository,
                                PackagingStyleRepository styleRepository) {
        this.packagingTypeRepository = packagingTypeRepository;
        this.productsRepository = productsRepository;
        this.materialRepository = materialRepository;
        this.styleRepository = styleRepository;
    }

    @Transactional(readOnly = true)
    public List<PackagingTypeResponse> list() {
        Map<String, Long> counts = new HashMap<>();
        for (Object[] row : productsRepository.countActiveProductsByPackagingType()) {
            counts.put((String) row[0], (Long) row[1]);
        }
        return packagingTypeRepository.findAllByOrderBySortOrderAscKindAscSizeMlAscIdAsc().stream()
                .map(type -> PackagingTypeResponse.from(type, counts.getOrDefault(type.getCode(), 0L)))
                .toList();
    }

    @Transactional(readOnly = true)
    public boolean exists(String code) {
        return packagingTypeRepository.existsByCode(code);
    }

    @Transactional
    public PackagingTypeResponse create(PackagingTypeRequest request) {
        if (packagingTypeRepository.existsByCode(request.code())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Packaging type code already exists");
        }
        PackagingType type = new PackagingType();
        type.setCode(request.code());
        apply(type, request);
        return PackagingTypeResponse.from(packagingTypeRepository.save(type), 0);
    }

    /** Cập nhật thông số; mã giữ nguyên vì sản phẩm đang tham chiếu theo mã. */
    @Transactional
    public PackagingTypeResponse update(Long id, PackagingTypeRequest request) {
        PackagingType type = getById(id);
        apply(type, request);
        PackagingType saved = packagingTypeRepository.save(type);
        return PackagingTypeResponse.from(saved, productsRepository.countActiveByPackagingType(saved.getCode()));
    }

    @Transactional
    public void delete(Long id) {
        PackagingType type = getById(id);
        long used = productsRepository.countActiveByPackagingType(type.getCode());
        if (used > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Loại bao bì đang được " + used + " sản phẩm sử dụng, hãy đổi loại bao bì của các sản phẩm đó trước");
        }
        packagingTypeRepository.delete(type);
    }

    private PackagingType getById(Long id) {
        return packagingTypeRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Packaging type not found"));
    }

    private void apply(PackagingType type, PackagingTypeRequest request) {
        Integer feet = request.containerFeet();
        if (feet != null && feet != 20 && feet != 40) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Container must be 20 or 40 feet");
        }
        boolean hasCartonCount = request.options().stream().anyMatch(option -> option.cartonsPerContainer() != null);
        if (hasCartonCount && feet == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Container type is required when cartons per container is set");
        }
        PackagingMaterial material = materialRepository.findByCode(request.material())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "Unknown packaging material: " + request.material()));
        String styleCode = request.style() == null || request.style().isBlank() ? null : request.style();
        if (styleCode != null) {
            PackagingStyle style = styleRepository.findByCode(styleCode)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST,
                            "Unknown packaging style: " + styleCode));
            if (!style.getMaterialCode().equals(material.getCode())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                        "Kiểu bao bì không thuộc chất liệu đã chọn");
            }
        }
        if (packagingTypeRepository.existsCombination(material.getCode(), styleCode, request.sizeMl(), type.getId())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Đã có loại bao bì cùng chất liệu, kiểu và dung tích");
        }
        type.setMaterial(material.getCode());
        type.setKind(material.getKindCode());
        type.setSizeMl(request.sizeMl());
        type.setStyle(styleCode);
        type.setContainerFeet(feet);
        type.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
        type.getOptions().clear();
        request.options().forEach(option -> type.getOptions()
                .add(new PackagingOption(option.unitsPerCarton(), option.cartonsPerContainer())));
    }
}
