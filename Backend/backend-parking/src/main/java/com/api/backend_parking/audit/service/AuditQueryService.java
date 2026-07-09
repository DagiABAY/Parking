package com.api.backend_parking.audit.service;
import com.api.backend_parking.audit.dto.AuditLogResponse;

import java.util.List;

public interface AuditQueryService {

    List<AuditLogResponse> getAll();

}
