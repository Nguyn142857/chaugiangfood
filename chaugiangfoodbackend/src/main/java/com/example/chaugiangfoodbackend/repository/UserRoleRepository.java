package com.example.chaugiangfoodbackend.repository;

import com.example.chaugiangfoodbackend.entity.UserRole;
import com.example.chaugiangfoodbackend.entity.UserRoleId;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface UserRoleRepository extends JpaRepository<UserRole, UserRoleId> {
    List<UserRole> findAllById_UserId(Long userId);
}
