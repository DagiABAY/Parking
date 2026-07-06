package com.api.backend_parking.attendant.dto;

import java.util.UUID;

import lombok.Data;

@Data
public class CreateAttendantRequest {

    private String fullName;

    private String phoneNumber;

    private String password;

    private String employeeCode;

    private UUID parkingLotId;
}