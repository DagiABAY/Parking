package com.api.backend_parking.attendant.dto;
import java.time.LocalDateTime;
import java.util.UUID;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AttendantDashboardResponse {

    private String attendantName;

    private UUID parkingLotId;

    private String parkingLotName;

    private String parkingLotLocation;

    private long activeSessions;

    private long pendingApprovals;

    private long pendingExitConfirmations;

    private long todayApproved;

    private long todayCompleted;
}