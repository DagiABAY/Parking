package com.api.backend_parking.report.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class RevenueReportResponse {

    private Double todayRevenue;

    private Double yesterdayRevenue;

    private Double weeklyRevenue;

    private Double monthlyRevenue;

    private Double yearlyRevenue;

    private Double totalRevenue;
}