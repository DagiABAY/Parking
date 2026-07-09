package com.api.backend_parking.session.dto;

import java.time.LocalDateTime;
import java.util.UUID;

import com.api.backend_parking.session.model.SessionStatus;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class ParkingSessionAdminResponse {

    private UUID id;

    private String plateNumber;

    private String driverName;

    private String driverPhoneNumber;

    private String parkingLotName;

    private LocalDateTime entryTime;

    private LocalDateTime exitTime;

    private Double calculatedFee;

    private SessionStatus status;

}