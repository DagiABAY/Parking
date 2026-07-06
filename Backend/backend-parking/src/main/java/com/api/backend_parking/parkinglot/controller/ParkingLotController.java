package com.api.backend_parking.parkinglot.controller;

import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import com.api.backend_parking.parkinglot.dto.CreateParkingLotRequest;
import com.api.backend_parking.parkinglot.dto.ParkingLotResponse;
import com.api.backend_parking.parkinglot.service.ParkingLotService;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/admin/parking-lots")
@RequiredArgsConstructor
public class ParkingLotController {

    private final ParkingLotService service;

    @PostMapping
    public ParkingLotResponse create(@RequestBody CreateParkingLotRequest request) {
        return service.create(request);
    }

    @GetMapping
    public List<ParkingLotResponse> getAll() {
        return service.getAll();
    }

    @GetMapping("/{id}")
    public ParkingLotResponse getById(@PathVariable UUID id) {
        return service.getById(id);
    }
}