package com.api.backend_parking.auth.dto;

import lombok.Builder;
import lombok.Data;
public record AuthResponse(String accessToken, String refreshToken) {}
