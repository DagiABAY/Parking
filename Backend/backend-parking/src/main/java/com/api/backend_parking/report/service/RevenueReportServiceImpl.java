package com.api.backend_parking.report.service;

import java.time.LocalDate;
import java.time.LocalDateTime;

import org.springframework.stereotype.Service;

import com.api.backend_parking.payment.model.PaymentStatus;
import com.api.backend_parking.payment.repository.PaymentRepository;
import com.api.backend_parking.report.dto.RevenueReportResponse;

import lombok.RequiredArgsConstructor;


@Service
@RequiredArgsConstructor
public class RevenueReportServiceImpl implements RevenueReportService {


    private final PaymentRepository paymentRepository;


    @Override
    public RevenueReportResponse getRevenueReport() {


        LocalDate today = LocalDate.now();


        LocalDateTime todayStart =
                today.atStartOfDay();

        LocalDateTime tomorrowStart =
                today.plusDays(1)
                .atStartOfDay();


        LocalDateTime yesterdayStart =
                today.minusDays(1)
                .atStartOfDay();


        LocalDateTime weekStart =
                today.minusDays(today.getDayOfWeek().getValue() - 1)
                .atStartOfDay();


        LocalDateTime monthStart =
                today.withDayOfMonth(1)
                .atStartOfDay();


        LocalDateTime yearStart =
                today.withDayOfYear(1)
                .atStartOfDay();



        return RevenueReportResponse.builder()

                .todayRevenue(
                    paymentRepository.getRevenueBetween(
                        PaymentStatus.PAID,
                        todayStart,
                        tomorrowStart))

                .yesterdayRevenue(
                    paymentRepository.getRevenueBetween(
                        PaymentStatus.PAID,
                        yesterdayStart,
                        todayStart))

                .weeklyRevenue(
                    paymentRepository.getRevenueBetween(
                        PaymentStatus.PAID,
                        weekStart,
                        tomorrowStart))

                .monthlyRevenue(
                    paymentRepository.getRevenueBetween(
                        PaymentStatus.PAID,
                        monthStart,
                        tomorrowStart))

                .yearlyRevenue(
                    paymentRepository.getRevenueBetween(
                        PaymentStatus.PAID,
                        yearStart,
                        tomorrowStart))

                .totalRevenue(
                    paymentRepository.getTotalRevenue(
                        PaymentStatus.PAID))

                .build();
    }
}