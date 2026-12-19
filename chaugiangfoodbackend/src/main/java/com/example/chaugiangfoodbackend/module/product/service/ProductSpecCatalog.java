package com.example.chaugiangfoodbackend.module.product.service;

import com.example.chaugiangfoodbackend.repository.PackagingTypeRepository;
import com.example.chaugiangfoodbackend.repository.ProductionModelRepository;
import com.example.chaugiangfoodbackend.repository.ShelfLifeOptionRepository;
import org.springframework.stereotype.Component;

/**
 * Kiểm tra giá trị trong bảng thông số sản phẩm có nằm trong danh sách admin quản lý không:
 * loại bao bì, nguyên liệu (OEM / ODM ...), mốc hạn sử dụng.
 */
@Component
public class ProductSpecCatalog {
    private final PackagingTypeRepository packagingTypeRepository;
    private final ProductionModelRepository productionModelRepository;
    private final ShelfLifeOptionRepository shelfLifeOptionRepository;

    public ProductSpecCatalog(PackagingTypeRepository packagingTypeRepository,
                              ProductionModelRepository productionModelRepository,
                              ShelfLifeOptionRepository shelfLifeOptionRepository) {
        this.packagingTypeRepository = packagingTypeRepository;
        this.productionModelRepository = productionModelRepository;
        this.shelfLifeOptionRepository = shelfLifeOptionRepository;
    }

    public boolean hasPackagingType(String code) {
        return packagingTypeRepository.existsByCode(code);
    }

    public boolean hasProductionModel(String code) {
        return productionModelRepository.existsByCode(code);
    }

    public boolean hasShelfLife(Integer months) {
        return shelfLifeOptionRepository.existsByMonths(months);
    }
}
