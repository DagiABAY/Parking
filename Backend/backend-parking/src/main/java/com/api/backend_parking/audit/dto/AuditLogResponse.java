package com.api.backend_parking.audit.dto;

import java.time.LocalDateTime;
import java.util.UUID;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class AuditLogResponse {

    private UUID id;

    private String username;

    private String fullName;

    private String role;

    private String action;

    private String entity;

    private UUID entityId;

    private String description;

    private LocalDateTime createdAt;

}