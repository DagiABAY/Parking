package com.api.backend_parking.session.service;

import java.util.List;
import java.util.UUID;

import com.api.backend_parking.session.dto.CreateSessionRequest;
import com.api.backend_parking.session.dto.ParkingSessionAdminResponse;
import com.api.backend_parking.session.dto.SessionResponse;

public interface ParkingSessionService {

    SessionResponse createEntryRequest(CreateSessionRequest request, String phoneNumber);

    SessionResponse approveEntry(UUID sessionId, String phoneNumber);

    SessionResponse rejectEntry(UUID sessionId, String phoneNumber);

    SessionResponse exit(UUID sessionId, String phoneNumber);

    List<SessionResponse> getPendingSessions(String phoneNumber);

    List<SessionResponse> getAllSessions(String phoneNumber);

    SessionResponse getCurrentSession(String phoneNumber);

    List<SessionResponse> getDriverHistory(String phoneNumber);

    SessionResponse cancelSession(UUID sessionId, String phoneNumber);

    // SessionResponse requestExit(
    //         UUID sessionId,
    //         String phoneNumber);


    List<ParkingSessionAdminResponse> getAllSessions();
}