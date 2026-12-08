package com.example.chaugiangfoodbackend.module.auth.dto;

public record LoginResponse(String accessToken, String tokenType, long expiresIn) {}
