package com.example.chaugiangfoodbackend.module.productspec.service;

import com.example.chaugiangfoodbackend.entity.ProductionModel;
import com.example.chaugiangfoodbackend.module.productspec.dto.ProductionModelRequest;
import com.example.chaugiangfoodbackend.module.productspec.dto.ProductionModelResponse;
import com.example.chaugiangfoodbackend.repository.ProductionModelRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Mô hình nguyên liệu (bảng production_models). Sản phẩm lưu mã trong products.production_model,
 * nên mã không đổi được sau khi tạo và không xóa được mô hình đang có sản phẩm dùng.
 */
@Service
public class ProductionModelService {
    private final ProductionModelRepository repository;
    private final ProductsRepository productsRepository;

    public ProductionModelService(ProductionModelRepository repository, ProductsRepository productsRepository) {
        this.repository = repository;
        this.productsRepository = productsRepository;
    }

    @Transactional(readOnly = true)
    public List<ProductionModelResponse> list() {
        Map<String, Long> counts = new HashMap<>();
        for (Object[] row : productsRepository.countActiveProductsByProductionModel()) {
            counts.put((String) row[0], (Long) row[1]);
        }
        return repository.findAllByOrderBySortOrderAscIdAsc().stream()
                .map(model -> ProductionModelResponse.from(model, counts.getOrDefault(model.getCode(), 0L)))
                .toList();
    }

    @Transactional
    public ProductionModelResponse create(ProductionModelRequest request) {
        if (repository.existsByCode(request.code())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mã nguyên liệu đã tồn tại");
        }
        ProductionModel model = new ProductionModel();
        model.setCode(request.code());
        apply(model, request);
        return ProductionModelResponse.from(repository.save(model), 0);
    }

    /** Cập nhật tên / thứ tự; mã giữ nguyên vì sản phẩm đang tham chiếu theo mã. */
    @Transactional
    public ProductionModelResponse update(Long id, ProductionModelRequest request) {
        ProductionModel model = getById(id);
        apply(model, request);
        ProductionModel saved = repository.save(model);
        return ProductionModelResponse.from(saved, productsRepository.countActiveByProductionModel(saved.getCode()));
    }

    @Transactional
    public void delete(Long id) {
        ProductionModel model = getById(id);
        long used = productsRepository.countActiveByProductionModel(model.getCode());
        if (used > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Nguyên liệu đang được " + used + " sản phẩm sử dụng, hãy đổi ở các sản phẩm đó trước");
        }
        repository.delete(model);
    }

    private ProductionModel getById(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Production model not found"));
    }

    private void apply(ProductionModel model, ProductionModelRequest request) {
        model.setName(request.name().trim());
        model.setNameEn(blankToNull(request.nameEn()));
        model.setNameZh(blankToNull(request.nameZh()));
        model.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
