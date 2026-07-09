package com.api.backend_parking.audit.service;

import java.util.UUID;

import com.api.backend_parking.audit.model.AuditAction;
import com.api.backend_parking.audit.model.AuditEntity;

public interface AuditService {

    void log(
            AuditAction action,
            AuditEntity entity,
            UUID entityId,
            String description);

}