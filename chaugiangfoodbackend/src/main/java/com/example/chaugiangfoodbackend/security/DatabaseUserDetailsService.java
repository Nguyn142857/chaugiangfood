package com.example.chaugiangfoodbackend.security;

import com.example.chaugiangfoodbackend.entity.UserRole;
import com.example.chaugiangfoodbackend.repository.RoleRepository;
import com.example.chaugiangfoodbackend.repository.UserRepository;
import com.example.chaugiangfoodbackend.repository.UserRoleRepository;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class DatabaseUserDetailsService implements UserDetailsService {
    private final UserRepository userRepository;
    private final UserRoleRepository userRoleRepository;
    private final RoleRepository roleRepository;

    public DatabaseUserDetailsService(UserRepository userRepository,
                                      UserRoleRepository userRoleRepository,
                                      RoleRepository roleRepository) {
        this.userRepository = userRepository;
        this.userRoleRepository = userRoleRepository;
        this.roleRepository = roleRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        var user = userRepository.findByEmailAndActiveTrueAndDeletedAtIsNull(email)
                .orElseThrow(() -> new UsernameNotFoundException("Invalid email or password"));
        List<Long> roleIds = userRoleRepository.findAllById_UserId(user.getId()).stream()
                .map(UserRole::getId)
                .map(id -> id.getRoleId())
                .toList();
        var authorities = roleRepository.findAllByIdIn(roleIds).stream()
                .map(role -> new SimpleGrantedAuthority("ROLE_" + role.getCode()))
                .toList();
        return org.springframework.security.core.userdetails.User.withUsername(user.getEmail())
                .password(user.getPasswordHash())
                .authorities(authorities)
                .build();
    }
}
