package com.api.backend_parking.attendant.dto;

import com.api.backend_parking.attendant.model.AttendantStatus;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class UpdateAttendantStatusRequest {

    @NotNull
    private AttendantStatus status;
}
