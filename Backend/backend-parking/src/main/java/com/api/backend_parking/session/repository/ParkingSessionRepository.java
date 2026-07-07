package com.api.backend_parking.session.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.api.backend_parking.session.model.ParkingSession;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.user.model.User;

public interface ParkingSessionRepository extends JpaRepository<ParkingSession, UUID> {

    List<ParkingSession> findByStatusAndParkingLotId(SessionStatus status, UUID parkingLotId);

    List<ParkingSession> findByParkingLotId(UUID parkingLotId);

    boolean existsByDriverAndStatusIn(User driver, List<SessionStatus> statuses);

    Optional<ParkingSession> findFirstByDriverAndStatusIn(User driver, List<SessionStatus> statuses);

    List<ParkingSession> findByDriverAndStatusOrderByExitTimeDesc(
            User driver,
            SessionStatus status);

    Optional<ParkingSession> findByIdAndDriver(
            UUID id,
            User driver);

    Optional<ParkingSession> findByDriverPhoneNumberAndStatus(
            String phoneNumber,
            SessionStatus status);
}