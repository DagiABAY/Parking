package com.api.backend_parking.audit.service;

import java.util.List;

import org.springframework.stereotype.Service;

import com.api.backend_parking.audit.dto.AuditLogResponse;
import com.api.backend_parking.audit.mapper.AuditLogMapper;
import com.api.backend_parking.audit.repository.AuditLogRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class AuditQueryServiceImpl implements AuditQueryService {

    private final AuditLogRepository repository;

    private final AuditLogMapper mapper;

    @Override
    public List<AuditLogResponse> getAll() {

        return repository.findAllByOrderByCreatedAtDesc()
                .stream()
                .map(mapper::toResponse)
                .toList();

    }

}