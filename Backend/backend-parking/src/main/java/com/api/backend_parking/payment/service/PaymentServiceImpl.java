package com.api.backend_parking.payment.service;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.attendant.repository.AttendantRepository;
import com.api.backend_parking.audit.model.AuditAction;
import com.api.backend_parking.audit.model.AuditEntity;
import com.api.backend_parking.audit.service.AuditService;
import com.api.backend_parking.exception.BusinessException;
import com.api.backend_parking.exception.DuplicateResourceException;
import com.api.backend_parking.exception.ResourceNotFoundException;
import com.api.backend_parking.exception.UnauthorizedOperationException;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.payment.dto.PaidSessionResponse;
import com.api.backend_parking.payment.dto.PaymentPreviewResponse;
import com.api.backend_parking.payment.dto.PaymentResponse;
import com.api.backend_parking.payment.model.Payment;
import com.api.backend_parking.payment.model.PaymentInitiator;
import com.api.backend_parking.payment.model.PaymentMethod;
import com.api.backend_parking.payment.model.PaymentStatus;
import com.api.backend_parking.payment.repository.PaymentRepository;
import com.api.backend_parking.session.model.ParkingSession;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.session.repository.ParkingSessionRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class PaymentServiceImpl implements PaymentService {

        private final ParkingSessionRepository sessionRepository;

        private final PaymentRepository paymentRepository;
        private final AttendantRepository attendantRepository;
        private final ParkingLotRepository parkingLotRepository;
        private final AuditService auditService;

        @Override
        public PaymentPreviewResponse previewPayment(String phoneNumber) {

                ParkingSession session = sessionRepository
                                .findByDriverPhoneNumberAndStatus(
                                                phoneNumber,
                                                SessionStatus.ACTIVE)
                                .orElseThrow(() -> new RuntimeException("No active parking session"));

                long minutes = Duration
                                .between(
                                                session.getEntryTime(),
                                                LocalDateTime.now())
                                .toMinutes();

                double hours = Math.ceil(minutes / 60.0);

                double fee = hours *
                                session.getParkingLot().getHourlyRate();

                return PaymentPreviewResponse.builder()
                                .parkingLotName(session.getParkingLot().getName())
                                .plateNumber(session.getPlateNumber())
                                .hourlyRate(session.getParkingLot().getHourlyRate())
                                .durationMinutes(minutes)
                                .amount(fee)
                                .build();
        }

        @Override
        @Transactional
        public PaymentResponse pay(String phoneNumber) {

                ParkingSession session = sessionRepository
                                .findByDriverPhoneNumberAndStatus(
                                                phoneNumber,
                                                SessionStatus.ACTIVE)
                                .orElseThrow(() -> new ResourceNotFoundException("No active parking session"));

                if (paymentRepository.existsByParkingSessionId(session.getId())) {

                        throw new DuplicateResourceException(
                                        "Payment already exists for this parking session.");
                }

                long minutes = Duration
                                .between(
                                                session.getEntryTime(),
                                                LocalDateTime.now())
                                .toMinutes();

                double hours = Math.ceil(minutes / 60.0);

                double amount = hours *
                                session.getParkingLot().getHourlyRate();

                Payment payment = Payment.builder()
                                .parkingSession(session)
                                .amount(amount)
                                .status(PaymentStatus.PAID)
                                .method(PaymentMethod.MOBILE_APP)
                                .initiatedBy(PaymentInitiator.DRIVER)
                                .createdAt(LocalDateTime.now())
                                .paidAt(LocalDateTime.now())
                                .build();

                paymentRepository.save(payment);

                auditService.log(
                                AuditAction.COMPLETE_PAYMENT,
                                AuditEntity.PAYMENT,
                                payment.getId(),
                                String.format(
                                                "Completed payment for parking session '%s' with amount '%.2f' vehicle '%s'",
                                                payment.getParkingSession().getId(),
                                                payment.getAmount(),
                                                payment.getParkingSession().getPlateNumber()));
                return PaymentResponse.builder()
                                .id(payment.getId())
                                .amount(payment.getAmount())
                                .status(payment.getStatus())
                                .method(payment.getMethod())
                                .paidAt(payment.getPaidAt())
                                .build();
        }

        @Override
        public List<PaidSessionResponse> getPaidSessions(String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new UnauthorizedOperationException("Attendant not found"));

                return paymentRepository
                                .findByStatusAndParkingSessionStatusAndParkingSessionParkingLotId(
                                                PaymentStatus.PAID,
                                                SessionStatus.ACTIVE,
                                                attendant.getParkingLot().getId())
                                .stream()
                                .map(this::mapPaidSession)
                                .toList();
        }

        @Override
        public long countPaidSessions(String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new UnauthorizedOperationException("Attendant not found"));

                return paymentRepository
                                .countByStatusAndParkingSessionStatusAndParkingSessionParkingLotId(
                                                PaymentStatus.PAID,
                                                SessionStatus.ACTIVE,
                                                attendant.getParkingLot().getId());
        }

        @Override
        @Transactional
        public void confirmExit(UUID paymentId, String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                Payment payment = paymentRepository
                                .findById(paymentId)
                                .orElseThrow(() -> new ResourceNotFoundException("Payment not found"));

                ParkingSession session = payment.getParkingSession();

                if (!session.getParkingLot().getId()
                                .equals(attendant.getParkingLot().getId())) {

                        throw new UnauthorizedOperationException(
                                        "You are not assigned to this parking lot");
                }

                if (payment.getStatus() != PaymentStatus.PAID) {

                        throw new BusinessException(
                                        "Payment has not been completed");
                }

                if (session.getStatus() != SessionStatus.ACTIVE) {

                        throw new DuplicateResourceException(
                                        "Session is already completed");
                }

                session.setStatus(SessionStatus.COMPLETED);

                session.setExitTime(LocalDateTime.now());

                session.setCalculatedFee(payment.getAmount());

                ParkingLot lot = session.getParkingLot();

                lot.setAvailableSpaces(
                                lot.getAvailableSpaces() + 1);

                sessionRepository.save(session);

                parkingLotRepository.save(lot);

                auditService.log(
                                AuditAction.CONFIRM_EXIT,
                                AuditEntity.PAYMENT,
                                payment.getId(),
                                String.format(
                                                "Confirmed exit for parking session '%s' with vehicle '%s'",
                                                session.getId(),
                                                session.getPlateNumber()));
        }


     @Override
        public List<PaidSessionResponse> getAllPaidSessions(String phoneNumber) {


                return paymentRepository
                                .findByStatusAndParkingSessionStatus(
                                                PaymentStatus.PAID,
                                                SessionStatus.COMPLETED)
                                .stream()
                                .map(this::mapPaidSession)
                                .toList();
        }
        
        private PaidSessionResponse mapPaidSession(Payment payment) {

                ParkingSession session = payment.getParkingSession();

                return PaidSessionResponse.builder()
                                .paymentId(payment.getId())
                                .sessionId(session.getId())
                                .plateNumber(session.getPlateNumber())
                                .parkingLotName(session.getParkingLot().getName())
                                .amount(payment.getAmount())
                                .paidAt(payment.getPaidAt())
                                .entryTime(session.getEntryTime())
                                .build();
        }
}
