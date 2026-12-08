package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.Customer;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CustomerRepository extends JpaRepository<Customer, Long> {}
