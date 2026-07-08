package com.api.backend_parking.attendant.model;

import java.time.LocalDateTime;
import java.util.UUID;

import com.api.backend_parking.common.BaseEntity;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.user.model.User;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "attendants")
public class Attendant extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @OneToOne(optional = false)
    @JoinColumn(name = "user_id", unique = true)
    private User user;

    @ManyToOne(optional = false)
    @JoinColumn(name = "parking_lot_id")
    private ParkingLot parkingLot;

    @Column(nullable = false, unique = true)
    private String employeeCode;

    @Enumerated(EnumType.STRING)
    private AttendantStatus status;

    private LocalDateTime assignedAt;
}
