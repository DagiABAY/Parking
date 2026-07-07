package com.api.backend_parking.payment.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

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
}