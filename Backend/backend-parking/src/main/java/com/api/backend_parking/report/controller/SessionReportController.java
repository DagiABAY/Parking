package com.api.backend_parking.report.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.api.backend_parking.report.dto.SessionReportResponse;
import com.api.backend_parking.report.service.SessionReportService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/admin/reports")
@RequiredArgsConstructor
public class SessionReportController {

    private final SessionReportService service;

    @GetMapping("/sessions")
    public SessionReportResponse getReport() {

        return service.getSessionReport();

    }
}