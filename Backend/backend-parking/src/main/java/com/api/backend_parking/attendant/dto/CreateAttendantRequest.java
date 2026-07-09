package com.api.backend_parking.attendant.dto;

import java.util.UUID;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class CreateAttendantRequest {

    @NotBlank(message = "Full name is required.")
    @Size(max = 100, message = "Full name must not exceed 100 characters.")
    private String fullName;

    @NotBlank(message = "Phone number is required.")
    @Pattern(regexp = "^09\\d{8}$", message = "Phone number must be in the format 09XXXXXXXX.")
    private String phoneNumber;

    // @NotBlank(message = "Password is required.")
    // @Size(min = 4, message = "Password must be at least 4 characters.")
    private String password;

    @NotBlank(message = "Employee code is required.")
    @Size(max = 30, message = "Employee code must not exceed 30 characters.")
    private String employeeCode;

    @NotNull(message = "Parking lot is required.")
    private UUID parkingLotId;
}