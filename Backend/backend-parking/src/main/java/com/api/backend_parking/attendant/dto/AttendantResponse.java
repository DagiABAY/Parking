package com.api.backend_parking.attendant.dto;

import java.time.LocalDateTime;
import java.util.UUID;

import com.api.backend_parking.attendant.model.AttendantStatus;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class AttendantResponse {

    private UUID id;

    private UUID userId;

    private String fullName;

    private String phoneNumber;

    private String employeeCode;

    private UUID parkingLotId;

    private String parkingLotName;

    private AttendantStatus status;

    private LocalDateTime assignedAt;
}