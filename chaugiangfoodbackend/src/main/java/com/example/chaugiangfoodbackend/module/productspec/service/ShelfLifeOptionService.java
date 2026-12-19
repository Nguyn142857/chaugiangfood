package com.example.chaugiangfoodbackend.module.productspec.service;

import com.example.chaugiangfoodbackend.entity.ShelfLifeOption;
import com.example.chaugiangfoodbackend.module.productspec.dto.ShelfLifeOptionRequest;
import com.example.chaugiangfoodbackend.module.productspec.dto.ShelfLifeOptionResponse;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import com.example.chaugiangfoodbackend.repository.ShelfLifeOptionRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Các mốc hạn sử dụng (bảng shelf_life_options). Sản phẩm lưu số tháng trong products.shelf_life_months:
 * đổi số tháng của một mốc thì các sản phẩm đang dùng mốc đó được cập nhật theo.
 */
@Service
public class ShelfLifeOptionService {
    private final ShelfLifeOptionRepository repository;
    private final ProductsRepository productsRepository;

    public ShelfLifeOptionService(ShelfLifeOptionRepository repository, ProductsRepository productsRepository) {
        this.repository = repository;
        this.productsRepository = productsRepository;
    }

    @Transactional(readOnly = true)
    public List<ShelfLifeOptionResponse> list() {
        Map<Integer, Long> counts = new HashMap<>();
        for (Object[] row : productsRepository.countActiveProductsByShelfLife()) {
            counts.put((Integer) row[0], (Long) row[1]);
        }
        return repository.findAllByOrderByMonthsAsc().stream()
                .map(option -> ShelfLifeOptionResponse.from(option, counts.getOrDefault(option.getMonths(), 0L)))
                .toList();
    }

    @Transactional
    public ShelfLifeOptionResponse create(ShelfLifeOptionRequest request) {
        if (repository.existsByMonths(request.months())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mốc hạn sử dụng này đã có");
        }
        ShelfLifeOption option = new ShelfLifeOption();
        option.setMonths(request.months());
        return ShelfLifeOptionResponse.from(repository.save(option), 0);
    }

    @Transactional
    public ShelfLifeOptionResponse update(Long id, ShelfLifeOptionRequest request) {
        ShelfLifeOption option = getById(id);
        if (repository.existsByMonthsAndIdNot(request.months(), id)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mốc hạn sử dụng này đã có");
        }
        Integer oldMonths = option.getMonths();
        if (!oldMonths.equals(request.months())) {
            productsRepository.updateShelfLifeMonths(oldMonths, request.months());
        }
        option.setMonths(request.months());
        ShelfLifeOption saved = repository.save(option);
        return ShelfLifeOptionResponse.from(saved, productsRepository.countActiveByShelfLife(saved.getMonths()));
    }

    @Transactional
    public void delete(Long id) {
        ShelfLifeOption option = getById(id);
        long used = productsRepository.countActiveByShelfLife(option.getMonths());
        if (used > 0) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Mốc hạn sử dụng đang được " + used + " sản phẩm sử dụng, hãy đổi ở các sản phẩm đó trước");
        }
        repository.delete(option);
    }

    private ShelfLifeOption getById(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Shelf life option not found"));
    }
}
