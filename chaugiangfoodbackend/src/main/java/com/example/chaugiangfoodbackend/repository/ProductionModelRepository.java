package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ProductionModel;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ProductionModelRepository extends JpaRepository<ProductionModel, Long> {
    List<ProductionModel> findAllByOrderBySortOrderAscIdAsc();

    boolean existsByCode(String code);
}
