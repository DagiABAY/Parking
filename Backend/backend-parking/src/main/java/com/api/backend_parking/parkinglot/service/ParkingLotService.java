package com.api.backend_parking.parkinglot.service;

import java.util.List;
import java.util.UUID;

import com.api.backend_parking.parkinglot.dto.CreateParkingLotRequest;
import com.api.backend_parking.parkinglot.dto.ParkingLotResponse;

public interface ParkingLotService {

    ParkingLotResponse create(CreateParkingLotRequest request);

    List<ParkingLotResponse> getAll();

    ParkingLotResponse getById(UUID id);

    ParkingLotResponse getByCode(String code);

}