package com.api.backend_parking.session.model;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;
import java.util.UUID;

import com.api.backend_parking.common.BaseEntity;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.payment.model.Payment;
import com.api.backend_parking.user.model.User;

@Entity
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ParkingSession extends BaseEntity{

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private String plateNumber;

    @ManyToOne
    @JoinColumn(name = "parking_lot_id")
    private ParkingLot parkingLot;

    private LocalDateTime entryTime;

    private LocalDateTime exitTime;

    private Double calculatedFee;

    @Enumerated(EnumType.STRING)
    private SessionStatus status;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "driver_id", nullable = false)
    private User driver;

    private LocalDateTime requestedAt;

    private LocalDateTime exitRequestedAt;

    @OneToOne(mappedBy = "parkingSession")
    private Payment payment;

}
