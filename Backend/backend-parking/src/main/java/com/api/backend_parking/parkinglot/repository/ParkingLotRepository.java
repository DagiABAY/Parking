package com.api.backend_parking.parkinglot.repository;

import com.api.backend_parking.parkinglot.model.ParkingLot;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.Optional;
import java.util.UUID;

public interface ParkingLotRepository extends JpaRepository<ParkingLot, UUID> {
    Optional<ParkingLot> findByCode(String code);

    long count();

    @Query("""
            SELECT COALESCE(SUM(p.totalSpaces),0)
            FROM ParkingLot p
            """)
    Integer getTotalSpaces();

    @Query("""
            SELECT COALESCE(SUM(p.availableSpaces),0)
            FROM ParkingLot p
            """)
    Integer getAvailableSpaces();
}