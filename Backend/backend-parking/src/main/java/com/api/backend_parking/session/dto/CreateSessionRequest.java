package com.api.backend_parking.session.dto;

import lombok.Data;

import java.util.UUID;

@Data
public class CreateSessionRequest {
    private UUID parkingLotId;
    private String plateNumber;
}