package com.api.backend_parking.session.dto;

import lombok.Data;

import java.util.UUID;

import jakarta.validation.constraints.NotNull;

@Data
public class CreateSessionRequest {

    @NotNull(message = "Parking lot ID is required.")
    private UUID parkingLotId;
    @NotNull(message = "Vehicle Plate Number is required.")
    private String plateNumber;
}