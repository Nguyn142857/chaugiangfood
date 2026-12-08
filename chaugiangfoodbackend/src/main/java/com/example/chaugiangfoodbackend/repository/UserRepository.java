package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmailAndActiveTrueAndDeletedAtIsNull(String email);
}
