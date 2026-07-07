package com.api.backend_parking.payment.dto;

import java.time.LocalDateTime;
import java.util.UUID;

import com.api.backend_parking.payment.model.PaymentMethod;
import com.api.backend_parking.payment.model.PaymentStatus;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class PaymentResponse {

    private UUID id;

    private Double amount;

    private PaymentStatus status;

    private PaymentMethod method;

    private LocalDateTime paidAt;
}