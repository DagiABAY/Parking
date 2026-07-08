package com.api.backend_parking.dashboard.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.api.backend_parking.dashboard.dto.DashboardResponse;
import com.api.backend_parking.dashboard.service.DashboardService;

import io.swagger.v3.oas.annotations.Operation;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/admin/dashboard")
@RequiredArgsConstructor
public class DashboardController {

    private final DashboardService dashboardService;

    @Operation(summary = "Dashboard summary")
    @GetMapping
    public DashboardResponse getDashboard() {

        return dashboardService.getDashboard();
    }

}