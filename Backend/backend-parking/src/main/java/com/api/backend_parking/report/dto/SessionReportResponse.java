package com.api.backend_parking.report.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class SessionReportResponse {

    private long totalSessions;

    private long todaySessions;

    private long activeSessions;

    private long completedSessions;

    private long cancelledSessions;

    private Double averageParkingDurationMinutes;
}