package com.api.backend_parking.attendant.service;

import java.util.List;
import java.util.UUID;

import com.api.backend_parking.attendant.dto.AttendantResponse;
import com.api.backend_parking.attendant.dto.CreateAttendantRequest;
import com.api.backend_parking.attendant.model.AttendantStatus;

public interface AttendantService {

    AttendantResponse create(CreateAttendantRequest request);

    List<AttendantResponse> getAll();

    AttendantResponse getById(UUID id);

    AttendantResponse changeStatus(UUID id, AttendantStatus status);

    void delete(UUID id);
}