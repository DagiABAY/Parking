package com.api.backend_parking.payment.service;

import java.util.List;
import java.util.UUID;

import com.api.backend_parking.payment.dto.PaidSessionResponse;
import com.api.backend_parking.payment.dto.PaymentPreviewResponse;
import com.api.backend_parking.payment.dto.PaymentResponse;

public interface PaymentService {

    PaymentPreviewResponse previewPayment(String phoneNumber);

    PaymentResponse pay(String phoneNumber);

    List<PaidSessionResponse> getPaidSessions(String phoneNumber);
    List<PaidSessionResponse> getAllPaidSessions(String phoneNumber);
    long countPaidSessions(String phoneNumber);

    void confirmExit(UUID paymentId, String phoneNumber);
    
}