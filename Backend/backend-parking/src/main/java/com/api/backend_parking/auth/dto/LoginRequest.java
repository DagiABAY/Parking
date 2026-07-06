package com.api.backend_parking.auth.dto;


import lombok.Data;

@Data
public class LoginRequest {
    private String phoneNumber;
    private String password;
}