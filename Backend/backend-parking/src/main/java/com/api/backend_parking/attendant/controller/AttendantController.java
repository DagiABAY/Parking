package com.api.backend_parking.attendant.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import com.api.backend_parking.attendant.dto.AttendantResponse;
import com.api.backend_parking.attendant.dto.CreateAttendantRequest;
import com.api.backend_parking.attendant.dto.UpdateAttendantStatusRequest;
import com.api.backend_parking.attendant.model.AttendantStatus;
import com.api.backend_parking.attendant.service.AttendantService;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/admin/attendants")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class AttendantController {

    private final AttendantService attendantService;

    @PostMapping
    public ResponseEntity<AttendantResponse> create(
            @Valid @RequestBody CreateAttendantRequest request) {

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(attendantService.create(request));
    }

    @GetMapping
    public ResponseEntity<List<AttendantResponse>> getAll() {
        return ResponseEntity.ok(attendantService.getAll());
    }

    @GetMapping("/{id}")
    public ResponseEntity<AttendantResponse> getById(
            @PathVariable UUID id) {

        return ResponseEntity.ok(attendantService.getById(id));
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<AttendantResponse> changeStatus(
            @PathVariable UUID id,
            @Valid @RequestBody UpdateAttendantStatusRequest request) {

        return ResponseEntity.ok(
                attendantService.changeStatus(id, request.getStatus()));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @PathVariable UUID id) {

        attendantService.delete(id);

        return ResponseEntity.noContent().build();
    }
}