package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.ShelfLifeOption;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ShelfLifeOptionRepository extends JpaRepository<ShelfLifeOption, Long> {
    List<ShelfLifeOption> findAllByOrderByMonthsAsc();

    boolean existsByMonths(Integer months);

    boolean existsByMonthsAndIdNot(Integer months, Long id);
}
