package com.api.backend_parking.dashboard.service;

import java.time.LocalDate;
import java.time.LocalDateTime;

import org.springframework.stereotype.Service;

import com.api.backend_parking.attendant.repository.AttendantRepository;
import com.api.backend_parking.dashboard.dto.DashboardResponse;
import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.payment.model.PaymentStatus;
import com.api.backend_parking.payment.repository.PaymentRepository;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.session.repository.ParkingSessionRepository;
import com.api.backend_parking.user.model.Role;
import com.api.backend_parking.user.repository.UserRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class DashboardServiceImpl implements DashboardService {

    private final ParkingLotRepository parkingLotRepository;
    private final UserRepository userRepository;
    private final AttendantRepository attendantRepository;
    private final ParkingSessionRepository sessionRepository;
    private final PaymentRepository paymentRepository;

    @Override
    public DashboardResponse getDashboard() {
        LocalDateTime start = LocalDate.now().atStartOfDay();
        LocalDateTime end = start.plusDays(1);
        Integer totalSpaces = parkingLotRepository.getTotalSpaces();

        Integer availableSpaces = parkingLotRepository.getAvailableSpaces();

        Integer occupiedSpaces = totalSpaces - availableSpaces;

        Double occupancy = totalSpaces == 0
                ? 0.0
                : occupiedSpaces * 100.0 / totalSpaces;

        return DashboardResponse.builder()

                .totalParkingLots(parkingLotRepository.count())

                .totalDrivers(userRepository.countByRole(Role.DRIVER))

                .totalAttendants(attendantRepository.count())

                .activeSessions(
                        sessionRepository.countByStatus(SessionStatus.ACTIVE))

                .todaySessions(
                        sessionRepository.countByCreatedAtBetween(start, end))

                .cancelledSessionsToday(
                        sessionRepository.countByStatusAndCreatedAtBetween(
                                SessionStatus.CANCELLED,
                                start,
                                end))

                .todayRevenue(
                        paymentRepository.getRevenueBetween(
                                PaymentStatus.PAID,
                                start,
                                end))

                .totalRevenue(
                        paymentRepository.getTotalRevenue(
                                PaymentStatus.PAID))

                .completedPaymentsToday(
                        paymentRepository.countByStatusAndCreatedAtBetween(
                                PaymentStatus.PAID,
                                start,
                                end))

                .pendingPayments(
                        paymentRepository.countByStatus(
                                PaymentStatus.PENDING))

                .totalSpaces(totalSpaces)

                .availableSpaces(availableSpaces)

                .occupiedSpaces(occupiedSpaces)

                .occupancyPercentage(occupancy)

                .build();
    }
}