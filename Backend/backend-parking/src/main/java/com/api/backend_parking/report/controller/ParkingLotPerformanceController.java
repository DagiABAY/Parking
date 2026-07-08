package com.api.backend_parking.report.controller;

import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.api.backend_parking.report.dto.ParkingLotPerformanceResponse;
import com.api.backend_parking.report.service.ParkingLotPerformanceService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/admin/reports")
@RequiredArgsConstructor
public class ParkingLotPerformanceController {
    private final ParkingLotPerformanceService parkingLotPerformanceService;

    @GetMapping("/parking-lots")
    public List<ParkingLotPerformanceResponse> getPerformance() {

        return parkingLotPerformanceService.getParkingLotPerformance();

    }

}
