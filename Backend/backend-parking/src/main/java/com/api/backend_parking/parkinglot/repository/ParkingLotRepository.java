package com.api.backend_parking.parkinglot.repository;

import com.api.backend_parking.parkinglot.model.ParkingLot;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

public interface ParkingLotRepository extends JpaRepository<ParkingLot, UUID> {
}