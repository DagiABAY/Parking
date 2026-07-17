package com.api.backend_parking.parkinglot.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import com.api.backend_parking.parkinglot.dto.CreateParkingLotRequest;
import com.api.backend_parking.parkinglot.dto.ParkingLotResponse;
import com.api.backend_parking.parkinglot.service.ParkingLotService;

import jakarta.validation.Valid;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class ParkingLotController {

    private final ParkingLotService service;

    @PostMapping("/admin/parking-lots")
    public ParkingLotResponse create(@Valid @RequestBody CreateParkingLotRequest request) {
        return service.create(request);
    }

    @GetMapping("/admin/parking-lots")
    public List<ParkingLotResponse> getAll() {
        return service.getAll();
    }

   @GetMapping("/driver/parking-lots")
    public List<ParkingLotResponse> getAllForDriver() {
        return service.getAll();
    }

    @GetMapping("/admin/parking-lots/{id}")
    public ParkingLotResponse getById(@PathVariable UUID id) {
        return service.getById(id);
    }

   @GetMapping("/driver/parking-lots/{id}")
    public ParkingLotResponse getByIdForDriver(@PathVariable UUID id) {
        return service.getById(id);
    }
    @GetMapping("/public/parking-lots/code/{code}")
    public ParkingLotResponse getByCode(
            @PathVariable String code) {

        return service.getByCode(code);
    }
}