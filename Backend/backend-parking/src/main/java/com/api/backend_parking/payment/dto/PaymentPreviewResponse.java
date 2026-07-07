package com.api.backend_parking.payment.dto;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class PaymentPreviewResponse {

    private String parkingLotName;

    private String plateNumber;

    private Double amount;

    private Double hourlyRate;

    private Long durationMinutes;
}