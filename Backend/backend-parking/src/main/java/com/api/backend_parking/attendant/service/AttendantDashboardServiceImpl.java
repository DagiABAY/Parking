package com.api.backend_parking.attendant.service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Service;

import com.api.backend_parking.attendant.dto.AttendantDashboardResponse;
import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.attendant.repository.AttendantRepository;
import com.api.backend_parking.exception.UnauthorizedOperationException;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.payment.model.PaymentStatus;
import com.api.backend_parking.payment.repository.PaymentRepository;
import com.api.backend_parking.payment.service.PaymentService;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.session.repository.ParkingSessionRepository;
import com.api.backend_parking.user.model.User;
import com.api.backend_parking.user.repository.UserRepository;
import com.api.backend_parking.user.service.UserService;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class AttendantDashboardServiceImpl implements AttendantDashboardService {

        private final ParkingSessionRepository sessionRepository;
        private final AttendantRepository attendantRepository;
        private final PaymentService paymentService;

        @Override
        public AttendantDashboardResponse getDashboard(String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new UnauthorizedOperationException("Attendant not found"));

                ParkingLot parkingLot = attendant.getParkingLot();

                LocalDate today = LocalDate.now();

                LocalDateTime startOfDay = today.atStartOfDay();
                LocalDateTime endOfDay = today.atTime(LocalTime.MAX);

                long activeSessions = sessionRepository.countByParkingLotAndStatus(
                                parkingLot,
                                SessionStatus.ACTIVE);

                long pendingApprovals = sessionRepository.countByParkingLotAndStatus(
                                parkingLot,
                                SessionStatus.PENDING);

                long pendingExitConfirmations = paymentService.countPaidSessions(phoneNumber);

                long todayApproved = sessionRepository.countByParkingLotAndStatusAndEntryTimeBetween(
                                parkingLot,
                                SessionStatus.ACTIVE,
                                startOfDay,
                                endOfDay);

                long todayCompleted = sessionRepository.countByParkingLotAndStatusAndExitTimeBetween(
                                parkingLot,
                                SessionStatus.COMPLETED,
                                startOfDay,
                                endOfDay);

                return AttendantDashboardResponse.builder()
                                .attendantName(attendant.getUser().getFullName())
                                .parkingLotId(parkingLot.getId())
                                .parkingLotName(parkingLot.getName())
                                .parkingLotLocation(parkingLot.getLocation())
                                .activeSessions(activeSessions)
                                .pendingApprovals(pendingApprovals)
                                .pendingExitConfirmations(pendingExitConfirmations)
                                .todayApproved(todayApproved)
                                .todayCompleted(todayCompleted)
                                .build();
        }
}