package com.api.backend_parking.audit.controller;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.api.backend_parking.audit.dto.AuditLogResponse;
import com.api.backend_parking.audit.service.AuditQueryService;

import lombok.RequiredArgsConstructor;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/admin/audit-logs")
public class AuditController {

    private final AuditQueryService auditQueryService;

    @GetMapping
    public List<AuditLogResponse> getAll() {

        return auditQueryService.getAll();

    }

}