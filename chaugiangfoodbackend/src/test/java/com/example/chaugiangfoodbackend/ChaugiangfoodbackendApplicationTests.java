package com.example.chaugiangfoodbackend;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.domain.PageRequest;

import static org.junit.jupiter.api.Assertions.assertNotNull;

@SpringBootTest
class ChaugiangfoodbackendApplicationTests {
    @Autowired
    private ProductsRepository productsRepository;

    @Test
    void contextLoads() {
    }

    @Test
    void searchesActiveProductsWithOptionalCategoryFilter() {
        var result = productsRepository.search(null, ProductStatus.ACTIVE, null, null, PageRequest.of(0, 1));

        assertNotNull(result);
    }
}
