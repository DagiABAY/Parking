package com.api.backend_parking.session.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.UUID;

import com.api.backend_parking.session.model.SessionStatus;

@Data
@Builder
public class SessionResponse {

    private UUID id;
    private String plateNumber;
    private UUID parkingLotId;
    private LocalDateTime entryTime;
    private LocalDateTime exitTime;
    private Double calculatedFee;
    private SessionStatus status;
    private String parkingLotName;
    private String parkingLotLocation;
    private Double hourlyRate;
}