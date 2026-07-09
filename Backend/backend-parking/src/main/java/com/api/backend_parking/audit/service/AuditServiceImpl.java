package com.api.backend_parking.audit.service;

import java.util.UUID;

import org.springframework.stereotype.Service;

import com.api.backend_parking.audit.model.AuditAction;
import com.api.backend_parking.audit.model.AuditEntity;
import com.api.backend_parking.audit.model.AuditLog;
import com.api.backend_parking.audit.repository.AuditLogRepository;
import com.api.backend_parking.security.service.CurrentUserService;
import com.api.backend_parking.user.model.User;
import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class AuditServiceImpl implements AuditService {

    private final AuditLogRepository auditRepository;

    private final CurrentUserService currentUserService;

    @Override
    public void log(
            AuditAction action,
            AuditEntity entity,
            UUID entityId,
            String description) {

        User user;

        try {

            user = currentUserService.getCurrentUser();

        } catch (Exception ex) {

            return;

        }

        AuditLog audit = AuditLog.builder()
                .user(user)
                .action(action)
                .entity(entity)
                .entityId(entityId)
                .description(description)
                .build();

        auditRepository.save(audit);

    }

}