package com.api.backend_parking.report.service;

import java.util.List;

import com.api.backend_parking.report.dto.ParkingLotPerformanceResponse;

public interface ParkingLotPerformanceService {

    List<ParkingLotPerformanceResponse> getParkingLotPerformance();

}