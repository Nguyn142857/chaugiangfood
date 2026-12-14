package com.example.chaugiangfoodbackend.module.auth.controller;

import com.example.chaugiangfoodbackend.entity.User;
import com.example.chaugiangfoodbackend.module.auth.dto.LoginRequest;
import com.example.chaugiangfoodbackend.module.auth.dto.LoginResponse;
import com.example.chaugiangfoodbackend.repository.UserRepository;
import com.example.chaugiangfoodbackend.security.JwtTokenService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthenticationManager authenticationManager;
    private final UserRepository userRepository;
    private final JwtTokenService tokenService;
    private final long expirationSeconds;

    public AuthController(AuthenticationManager authenticationManager, UserRepository userRepository,
                          JwtTokenService tokenService,
                          @Value("${app.jwt.expiration-seconds:518400}") long expirationSeconds) {
        this.authenticationManager = authenticationManager;
        this.userRepository = userRepository;
        this.tokenService = tokenService;
        this.expirationSeconds = expirationSeconds;
    }

    @PostMapping("/login")
    @Transactional
    public LoginResponse login(@Valid @RequestBody LoginRequest request) {
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(request.email(), request.password()));
        } catch (org.springframework.security.core.AuthenticationException exception) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password");
        }
        User user = userRepository.findByEmailAndActiveTrueAndDeletedAtIsNull(request.email())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid email or password"));
        user.setLastLoginAt(LocalDateTime.now());
        return new LoginResponse(tokenService.createToken(user.getEmail()), "Bearer", expirationSeconds);
    }
}
