package com.api.backend_parking.payment.dto;

import java.time.LocalDateTime;
import java.util.UUID;

import lombok.Builder;
import lombok.Data;

@Builder
@Data
public class PaidSessionResponse {

    private UUID paymentId;

    private UUID sessionId;

    private String plateNumber;

    private String parkingLotName;

    private Double amount;

    private LocalDateTime paidAt;

    private LocalDateTime entryTime;
}