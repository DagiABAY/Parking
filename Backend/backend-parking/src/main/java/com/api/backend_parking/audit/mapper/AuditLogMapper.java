package com.api.backend_parking.audit.mapper;

import org.springframework.stereotype.Component;

import com.api.backend_parking.audit.dto.AuditLogResponse;
import com.api.backend_parking.audit.model.AuditLog;
import com.api.backend_parking.user.model.User;

@Component
public class AuditLogMapper {

    public AuditLogResponse toResponse(AuditLog audit) {

        User user = audit.getUser();

        return AuditLogResponse.builder()
                .id(audit.getId())
                .username(user != null ? user.getPhoneNumber() : null)
                .fullName(user != null ? user.getFullName() : null)
                .role(user != null ? user.getRole().name() : null)
                .action(audit.getAction().name())
                .entity(audit.getEntity().name())
                .entityId(audit.getEntityId())
                .description(audit.getDescription())
                .createdAt(audit.getCreatedAt())
                .build();
    }

}