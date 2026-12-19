package com.example.chaugiangfoodbackend.module.admin.service;

import com.example.chaugiangfoodbackend.entity.ProductCategoryMapping;
import com.example.chaugiangfoodbackend.entity.ProductCategoryMappingId;
import com.example.chaugiangfoodbackend.repository.CategoryRepository;
import com.example.chaugiangfoodbackend.repository.ContactRequestRepository;
import com.example.chaugiangfoodbackend.repository.NewsCategoryRepository;
import com.example.chaugiangfoodbackend.repository.NewsContentTypeRepository;
import com.example.chaugiangfoodbackend.repository.NewsRepository;
import com.example.chaugiangfoodbackend.repository.ProductCategoryMappingRepository;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import com.example.chaugiangfoodbackend.repository.RecruitmentApplicationRepository;
import com.example.chaugiangfoodbackend.repository.RecruitmentRepository;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class AdminManagementServiceTest {
    @Test
    void deletesCategoryMappingsLeftBySoftDeletedProducts() {
        ProductsRepository productsRepository = mock(ProductsRepository.class);
        NewsRepository newsRepository = mock(NewsRepository.class);
        RecruitmentRepository recruitmentRepository = mock(RecruitmentRepository.class);
        RecruitmentApplicationRepository applicationRepository = mock(RecruitmentApplicationRepository.class);
        ContactRequestRepository contactRequestRepository = mock(ContactRequestRepository.class);
        CategoryRepository categoryRepository = mock(CategoryRepository.class);
        NewsCategoryRepository newsCategoryRepository = mock(NewsCategoryRepository.class);
        ProductCategoryMappingRepository mappingRepository = mock(ProductCategoryMappingRepository.class);
        AdminManagementService service = new AdminManagementService(
                productsRepository,
                newsRepository,
                recruitmentRepository,
                applicationRepository,
                contactRequestRepository,
                categoryRepository,
                newsCategoryRepository,
                mappingRepository,
                mock(NewsContentTypeRepository.class)
        );

        ProductCategoryMapping mapping = new ProductCategoryMapping();
        mapping.setId(new ProductCategoryMappingId());
        when(categoryRepository.existsById(10L)).thenReturn(true);
        when(mappingRepository.existsActiveProductMappingByCategoryId(10L)).thenReturn(false);
        when(mappingRepository.findAllById_CategoryId(10L)).thenReturn(List.of(mapping));

        service.deleteProductCategory(10L);

        verify(mappingRepository).deleteAll(List.of(mapping));
        verify(mappingRepository).flush();
        verify(categoryRepository).deleteById(10L);
    }

    @Test
    void keepsCategoryWhenAnActiveProductUsesIt() {
        ProductsRepository productsRepository = mock(ProductsRepository.class);
        NewsRepository newsRepository = mock(NewsRepository.class);
        RecruitmentRepository recruitmentRepository = mock(RecruitmentRepository.class);
        RecruitmentApplicationRepository applicationRepository = mock(RecruitmentApplicationRepository.class);
        ContactRequestRepository contactRequestRepository = mock(ContactRequestRepository.class);
        CategoryRepository categoryRepository = mock(CategoryRepository.class);
        NewsCategoryRepository newsCategoryRepository = mock(NewsCategoryRepository.class);
        ProductCategoryMappingRepository mappingRepository = mock(ProductCategoryMappingRepository.class);
        AdminManagementService service = new AdminManagementService(
                productsRepository,
                newsRepository,
                recruitmentRepository,
                applicationRepository,
                contactRequestRepository,
                categoryRepository,
                newsCategoryRepository,
                mappingRepository,
                mock(NewsContentTypeRepository.class)
        );
        when(categoryRepository.existsById(10L)).thenReturn(true);
        when(mappingRepository.existsActiveProductMappingByCategoryId(10L)).thenReturn(true);

        ResponseStatusException exception = assertThrows(
                ResponseStatusException.class,
                () -> service.deleteProductCategory(10L)
        );

        assertEquals(409, exception.getStatusCode().value());
        verify(mappingRepository, never()).deleteAll(org.mockito.ArgumentMatchers.<Iterable<ProductCategoryMapping>>any());
        verify(categoryRepository, never()).deleteById(10L);
    }
}
