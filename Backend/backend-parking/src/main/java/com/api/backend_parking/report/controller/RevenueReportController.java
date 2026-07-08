package com.api.backend_parking.report.controller;

import org.springframework.web.bind.annotation.*;

import com.api.backend_parking.report.dto.RevenueReportResponse;
import com.api.backend_parking.report.service.RevenueReportService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/admin/reports")
@RequiredArgsConstructor
public class RevenueReportController {

    private final RevenueReportService revenueReportService;

    @GetMapping("/revenue")
    public RevenueReportResponse revenueReport() {

        return revenueReportService.getRevenueReport();

    }


}