package com.api.backend_parking.parkinglot.repository;

import com.api.backend_parking.parkinglot.model.ParkingLot;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface ParkingLotRepository extends JpaRepository<ParkingLot, UUID> {
    Optional<ParkingLot> findByCode(String code);
}