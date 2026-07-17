package com.api.backend_parking.session.repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.api.backend_parking.parkinglot.model.ParkingLot;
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

    long countByStatus(SessionStatus status);

    long countByCreatedAtBetween(
            LocalDateTime start,
            LocalDateTime end);

    long countByStatusAndCreatedAtBetween(
            SessionStatus status,
            LocalDateTime start,
            LocalDateTime end);

    long countByParkingLotId(UUID parkingLotId);

    long countByParkingLotIdAndStatus(
            UUID parkingLotId,
            SessionStatus status);

    long count();

    @Query(value = """
            SELECT COALESCE(
                AVG(
                    EXTRACT(EPOCH FROM (exit_time - entry_time)) / 60
                ),
                0
            )
            FROM parking_session
            WHERE status = :status
            AND exit_time IS NOT NULL
            """, nativeQuery = true)
    Double getAverageDurationMinutes(
            @Param("status") String status);

    List<ParkingSession> findAllByOrderByCreatedAtDesc();



      long countByParkingLotAndStatus(
            ParkingLot parkingLot,
            SessionStatus status
    );

    long countByParkingLotAndStatusAndEntryTimeBetween(
            ParkingLot parkingLot,
            SessionStatus status,
            LocalDateTime start,
            LocalDateTime end
    );

    long countByParkingLotAndStatusAndExitTimeBetween(
            ParkingLot parkingLot,
            SessionStatus status,
            LocalDateTime start,
            LocalDateTime end
    );

}
