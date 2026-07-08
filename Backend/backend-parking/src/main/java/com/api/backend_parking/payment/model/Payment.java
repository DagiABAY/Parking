package com.api.backend_parking.payment.model;

import java.time.LocalDateTime;
import java.util.UUID;

import com.api.backend_parking.common.BaseEntity;
import com.api.backend_parking.session.model.ParkingSession;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "payments")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Payment extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "session_id", nullable = false, unique = true)
    private ParkingSession parkingSession;

    @Column(nullable = false)
    private Double amount;

    @Enumerated(EnumType.STRING)
    private PaymentStatus status;

    @Enumerated(EnumType.STRING)
    private PaymentMethod method;

    @Enumerated(EnumType.STRING)
    private PaymentInitiator initiatedBy;

    private LocalDateTime createdAt;

    private LocalDateTime paidAt;
}