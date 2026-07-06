package com.api.backend_parking.session.repository;

import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.api.backend_parking.session.model.ParkingSession;
import com.api.backend_parking.session.model.SessionStatus;

public interface ParkingSessionRepository extends JpaRepository<ParkingSession, UUID> {

    List<ParkingSession> findByStatusAndParkingLotId(SessionStatus status, UUID parkingLotId);

    List<ParkingSession> findByParkingLotId(UUID parkingLotId);
}