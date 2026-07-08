package com.api.backend_parking.dashboard.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DashboardResponse {

    private long totalParkingLots;
    private long totalDrivers;
    private long totalAttendants;

    private long activeSessions;
    private long todaySessions;
    private long cancelledSessionsToday;

    private double todayRevenue;
    private double totalRevenue;

    private long completedPaymentsToday;
    private long pendingPayments;

    private Integer totalSpaces;
    private Integer availableSpaces;
    private Integer occupiedSpaces;

    private Double occupancyPercentage;
}