package com.api.backend_parking.session.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import com.api.backend_parking.payment.dto.PaidSessionResponse;
import com.api.backend_parking.session.dto.CreateSessionRequest;
import com.api.backend_parking.session.dto.ParkingSessionAdminResponse;
import com.api.backend_parking.session.dto.SessionResponse;
import com.api.backend_parking.session.service.ParkingSessionService;

import jakarta.validation.Valid;

import com.api.backend_parking.payment.service.PaymentService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/")
@RequiredArgsConstructor
public class ParkingSessionController {

    private final ParkingSessionService service;
    private final PaymentService paymentService;

    @PostMapping("/driver/sessions/entry")
    public SessionResponse createEntry(@Valid @RequestBody CreateSessionRequest request,
            Authentication authentication) {

        return service.createEntryRequest(request, authentication.getName());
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

    @GetMapping("/driver/sessions/current")
    public ResponseEntity<SessionResponse> current(
            Authentication authentication) {

        SessionResponse response = service.getCurrentSession(authentication.getName());

        return ResponseEntity.ok(response);
    }

    @GetMapping("/driver/sessions/history")
    public List<SessionResponse> history(
            Authentication authentication) {

        return service.getDriverHistory(
                authentication.getName());
    }

    @PostMapping("/driver/sessions/{id}/cancel")
    public SessionResponse cancel(
            @PathVariable UUID id,
            Authentication authentication) {

        return service.cancelSession(
                id,
                authentication.getName());
    }

    // @PostMapping("/driver/sessions/{id}/exit-request")
    // public SessionResponse requestExit(
    // @PathVariable UUID id,
    // Authentication authentication) {

    // return service.requestExit(
    // id,
    // authentication.getName());
    // }

    @GetMapping("/attendant/payments/paid")
    public List<PaidSessionResponse> getPaidSessions(
            Authentication authentication) {

        return paymentService.getPaidSessions(
                authentication.getName());
    }

    @GetMapping("/attendant/payments/paid/count")
    public long getPaidSessionsCount(
            Authentication authentication) {

        return paymentService.countPaidSessions(
                authentication.getName());
    }

    @PostMapping("/attendant/payments/{paymentId}/confirm-exit")
    public ResponseEntity<Void> confirmExit(
            @PathVariable UUID paymentId,
            Authentication authentication) {

        paymentService.confirmExit(
                paymentId,
                authentication.getName());

        return ResponseEntity.ok().build();
    }

    @GetMapping("/admin/sessions")
    public ResponseEntity<List<ParkingSessionAdminResponse>> getAllSessions() {

        return ResponseEntity.ok(
                service.getAllSessions());
    }

       @GetMapping("/admin/payments")
    public List<PaidSessionResponse> getAllPaidSessions(
            Authentication authentication) {

        return paymentService.getAllPaidSessions(
                authentication.getName());
    }
}
