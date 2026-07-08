package com.api.backend_parking.report.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.UUID;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class ParkingLotPerformanceResponse {

    private UUID parkingLotId;

    private String parkingLotName;

    private Integer totalSpaces;

    private Integer currentOccupancy;

    private Double occupancyPercentage;

    private Long totalSessions;

    private Long completedSessions;

    private Long activeSessions;

    private Double totalRevenue;
}