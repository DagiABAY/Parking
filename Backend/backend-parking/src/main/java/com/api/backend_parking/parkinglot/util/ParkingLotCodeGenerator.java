package com.api.backend_parking.parkinglot.util;

import org.springframework.stereotype.Component;

import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;

import lombok.RequiredArgsConstructor;

@Component
@RequiredArgsConstructor
public class ParkingLotCodeGenerator {

    private final ParkingLotRepository parkingLotRepository;

    public String generate() {

        long number = parkingLotRepository.count() + 1;

        return String.format("PK%04d", number);
    }
}
