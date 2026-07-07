package com.api.backend_parking.payment.controller;

import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.api.backend_parking.payment.dto.PaymentPreviewResponse;
import com.api.backend_parking.payment.dto.PaymentResponse;
import com.api.backend_parking.payment.service.PaymentService;

import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/api/driver/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    @PostMapping("/preview")
    public PaymentPreviewResponse preview(
            Authentication authentication) {


                System.out.println("Authentication name: " + authentication.getName());
        return paymentService.previewPayment(
                authentication.getName());
    }

    @PostMapping("/pay")
    public PaymentResponse pay(
            Authentication authentication) {

        return paymentService.pay(
                authentication.getName());
    }
}