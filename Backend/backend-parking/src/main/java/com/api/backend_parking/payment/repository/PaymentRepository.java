package com.api.backend_parking.payment.repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.api.backend_parking.payment.model.Payment;
import com.api.backend_parking.payment.model.PaymentStatus;
import com.api.backend_parking.session.model.SessionStatus;

public interface PaymentRepository extends JpaRepository<Payment, UUID> {

        Optional<Payment> findByParkingSessionId(UUID sessionId);

        boolean existsByParkingSessionId(UUID sessionId);

        List<Payment> findByStatusAndParkingSessionStatusAndParkingSessionParkingLotId(
                        PaymentStatus paymentStatus,
                        SessionStatus sessionStatus,
                        UUID parkingLotId);

        long countByStatusAndParkingSessionStatusAndParkingSessionParkingLotId(
                        PaymentStatus paymentStatus,
                        SessionStatus sessionStatus,
                        UUID parkingLotId);

        @Query("""
                        SELECT COALESCE(SUM(p.amount), 0)
                        FROM Payment p
                        WHERE p.status = :status
                        AND p.createdAt BETWEEN :start AND :end
                        """)
        Double getRevenueBetween(
                        @Param("status") PaymentStatus status,
                        @Param("start") LocalDateTime start,
                        @Param("end") LocalDateTime end);

        @Query("""
                        SELECT COALESCE(SUM(p.amount),0)
                        FROM Payment p
                        WHERE p.status = :status
                        """)
        Double getTotalRevenue(
                        @Param("status") PaymentStatus status);

        long countByStatus(PaymentStatus status);

        long countByStatusAndCreatedAtBetween(
                        PaymentStatus status,
                        LocalDateTime start,
                        LocalDateTime end);

        @Query("""
                        SELECT COALESCE(SUM(p.amount),0)
                        FROM Payment p
                        WHERE p.status = :status
                        AND p.parkingSession.parkingLot.id = :parkingLotId
                        """)
        Double getRevenueByParkingLot(
                        @Param("status") PaymentStatus status,
                        @Param("parkingLotId") UUID parkingLotId);

        List<Payment> findByStatusAndParkingSessionStatus(
                        PaymentStatus paymentStatus,
                        SessionStatus sessionStatus);

        // long countByStatus(PaymentStatus status);

}