package com.api.backend_parking.audit.model;

import java.util.UUID;

import com.api.backend_parking.common.BaseEntity;
import com.api.backend_parking.user.model.User;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AuditLog extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @Enumerated(EnumType.STRING)
    private AuditAction action;

    @Enumerated(EnumType.STRING)
    private AuditEntity entity;

    private UUID entityId;

    @Column(length = 500)
    private String description;

}