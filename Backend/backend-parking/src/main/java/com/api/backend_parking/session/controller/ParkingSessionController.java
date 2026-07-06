package com.api.backend_parking.session.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import com.api.backend_parking.parkinglot.dto.ParkingLotResponse;
import com.api.backend_parking.session.dto.CreateSessionRequest;
import com.api.backend_parking.session.dto.SessionResponse;
import com.api.backend_parking.session.service.ParkingSessionService;
import org.springframework.security.core.Authentication;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/")
@RequiredArgsConstructor
public class ParkingSessionController {

    private final ParkingSessionService service;

    @PostMapping("/driver/sessions/entry")
    public SessionResponse createEntry(@RequestBody CreateSessionRequest request) {
        return service.createEntryRequest(request);
    }

    @PostMapping("/attendant/sessions/{id}/approve")
    public SessionResponse approve(
            @PathVariable UUID id,
            Authentication authentication) {

        return service.approveEntry(id, authentication.getName());
    }

    @PostMapping("/attendant/sessions/{id}/reject")
    public SessionResponse reject(@PathVariable UUID id, Authentication authentication) {
        return service.rejectEntry(id, authentication.getName());
    }

    @PostMapping("/attendant/sessions/{id}/exit")
    public SessionResponse exit(@PathVariable UUID id, Authentication authentication) {
        return service.exit(id, authentication.getName());
    }

    @GetMapping("/attendant/sessions/pending")
    public List<SessionResponse> pending(Authentication authentication) {
        return service.getPendingSessions(authentication.getName());
    }

    @GetMapping("/attendant/sessions")
    public List<SessionResponse> getAll(Authentication authentication) {
        return service.getAllSessions(authentication.getName());
    }
}
