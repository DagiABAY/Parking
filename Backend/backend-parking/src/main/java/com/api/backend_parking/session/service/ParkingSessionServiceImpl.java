package com.api.backend_parking.session.service;

import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.attendant.repository.AttendantRepository;
import com.api.backend_parking.audit.model.AuditAction;
import com.api.backend_parking.audit.model.AuditEntity;
import com.api.backend_parking.audit.service.AuditService;
import com.api.backend_parking.exception.BusinessException;
import com.api.backend_parking.exception.ResourceNotFoundException;
import com.api.backend_parking.exception.UnauthorizedOperationException;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.session.dto.CreateSessionRequest;
import com.api.backend_parking.session.dto.ParkingSessionAdminResponse;
import com.api.backend_parking.session.dto.SessionResponse;
import com.api.backend_parking.session.model.ParkingSession;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.session.repository.ParkingSessionRepository;
import com.api.backend_parking.user.model.User;
import com.api.backend_parking.user.repository.UserRepository;

import lombok.RequiredArgsConstructor;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ParkingSessionServiceImpl implements ParkingSessionService {

        private final ParkingSessionRepository sessionRepo;
        private final ParkingLotRepository lotRepo;
        private final AttendantRepository attendantRepository;
        private final UserRepository userRepository;
        private final AuditService auditService;

        @Override
        public SessionResponse createEntryRequest(CreateSessionRequest request, String phoneNumber) {

                User driver = userRepository.findByPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Driver not found"));

                if (sessionRepo.existsByDriverAndStatusIn(
                                driver,
                                List.of(SessionStatus.PENDING, SessionStatus.ACTIVE))) {

                        throw new BusinessException(
                                        "You already have an active or pending parking session.");
                }
                ParkingLot lot = lotRepo.findById(request.getParkingLotId())
                                .orElseThrow(() -> new ResourceNotFoundException("Parking lot not found"));

                if (lot.getAvailableSpaces() <= 0) {
                        throw new BusinessException(
                                        "Parking lot is full.");
                }
                ParkingSession session = ParkingSession.builder()
                                .driver(driver)
                                .parkingLot(lot)
                                .requestedAt(LocalDateTime.now())
                                .plateNumber(request.getPlateNumber().trim().toUpperCase())
                                .status(SessionStatus.PENDING)
                                .build();

                ParkingSession saved = sessionRepo.save(session);

                auditService.log(
                                AuditAction.CREATE_SESSION,
                                AuditEntity.PARKING_SESSION,
                                session.getId(),
                                String.format(
                                                "Requested parking session for vehicle '%s'",
                                                session.getPlateNumber()));

                return map(saved);
        }

        @Override
        public SessionResponse approveEntry(UUID sessionId, String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                ParkingSession session = sessionRepo.findById(sessionId)
                                .orElseThrow(() -> new ResourceNotFoundException("Session not found"));

                if (session.getStatus() != SessionStatus.PENDING) {
                        throw new BusinessException("Only pending sessions can be approved.");
                }
                if (!session.getParkingLot().getId()
                                .equals(attendant.getParkingLot().getId())) {

                        throw new AccessDeniedException(
                                        "You are not assigned to this parking lot.");
                }
                ParkingLot lot = session.getParkingLot();

                if (lot.getAvailableSpaces() <= 0) {
                        throw new BusinessException(
                                        "Parking lot is full.");
                }

                session.setStatus(SessionStatus.ACTIVE);
                session.setEntryTime(LocalDateTime.now());

                lot.setAvailableSpaces(lot.getAvailableSpaces() - 1);

                sessionRepo.save(session);
                lotRepo.save(lot);

                auditService.log(
                                AuditAction.APPROVE_SESSION,
                                AuditEntity.PARKING_SESSION,
                                session.getId(),
                                String.format(
                                                "Approved parking session for vehicle '%s'",
                                                session.getPlateNumber()));

                return map(session);
        }

        @Override
        public SessionResponse rejectEntry(UUID sessionId, String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                ParkingSession session = sessionRepo.findById(sessionId)
                                .orElseThrow(() -> new ResourceNotFoundException("Session not found"));

                if (!session.getParkingLot().getId()
                                .equals(attendant.getParkingLot().getId())) {

                        throw new UnauthorizedOperationException(
                                        "You are not assigned to this parking lot.");
                }
                session.setStatus(SessionStatus.REJECTED);

                auditService.log(
                                AuditAction.REJECT_SESSION,
                                AuditEntity.USER,
                                session.getId(),
                                String.format(
                                                "Rejected parking session for vehicle '%s'",
                                                session.getPlateNumber()));
                return map(sessionRepo.save(session));
        }

        @Override
        public SessionResponse exit(UUID sessionId, String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                ParkingSession session = sessionRepo.findById(sessionId)
                                .orElseThrow(() -> new ResourceNotFoundException("Session not found"));

                if (!session.getParkingLot().getId()
                                .equals(attendant.getParkingLot().getId())) {

                        throw new UnauthorizedOperationException(
                                        "You are not assigned to this parking lot.");
                }

                ParkingLot lot = session.getParkingLot();

                LocalDateTime exitTime = LocalDateTime.now();
                session.setExitTime(exitTime);

                long minutes = java.time.Duration.between(session.getEntryTime(), exitTime).toMinutes();

                double hours = Math.ceil(minutes / 60.0);

                double fee = hours * lot.getHourlyRate();

                session.setCalculatedFee(fee);
                session.setStatus(SessionStatus.COMPLETED);

                lot.setAvailableSpaces(lot.getAvailableSpaces() + 1);

                sessionRepo.save(session);
                lotRepo.save(lot);

                return map(session);
        }

        @Override
        public List<SessionResponse> getPendingSessions(String phoneNumber) {

                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                return sessionRepo.findByStatusAndParkingLotId(SessionStatus.PENDING, attendant.getParkingLot().getId())
                                .stream()
                                .map(this::map)
                                .toList();
        }

        @Override
        public List<SessionResponse> getAllSessions(String phoneNumber) {
                Attendant attendant = attendantRepository
                                .findByUserPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                return sessionRepo.findByParkingLotId(attendant.getParkingLot().getId())
                                .stream()
                                .map(this::map)
                                .toList();
        }

        @Override
        public SessionResponse getCurrentSession(String phoneNumber) {

                User driver = userRepository.findByPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Driver not found"));

                ParkingSession session = sessionRepo
                                .findFirstByDriverAndStatusIn(
                                                driver,
                                                List.of(
                                                                SessionStatus.ACTIVE,
                                                                SessionStatus.PENDING))
                                .orElseThrow(() -> new ResourceNotFoundException(
                                                "No active parking session found ."));
                Double fee = session.getCalculatedFee();
                if (session.getStatus() == SessionStatus.ACTIVE) {
                        fee = calculateCurrentFee(session);
                }
                session.setCalculatedFee(fee);
                return map(session);
        }

        private Double calculateCurrentFee(ParkingSession session) {

                LocalDateTime now = LocalDateTime.now();

                long minutes = Duration
                                .between(
                                                session.getEntryTime(),
                                                now)
                                .toMinutes();

                double hours = Math.ceil(minutes / 60.0);

                return hours * session.getParkingLot().getHourlyRate();
        }

        @Override
        public List<SessionResponse> getDriverHistory(String phoneNumber) {

                User driver = userRepository.findByPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Driver not found"));

                return sessionRepo
                                .findByDriverAndStatusOrderByExitTimeDesc(
                                                driver,
                                                SessionStatus.COMPLETED)
                                .stream()
                                .map(this::map)
                                .toList();
        }

        @Override
        public SessionResponse cancelSession(
                        UUID sessionId,
                        String phoneNumber) {

                User driver = userRepository
                                .findByPhoneNumber(phoneNumber)
                                .orElseThrow(() -> new ResourceNotFoundException("Driver not found"));

                ParkingSession session = sessionRepo.findByIdAndDriver(
                                sessionId,
                                driver)
                                .orElseThrow(() -> new ResourceNotFoundException(
                                                "Session not found"));

                if (session.getStatus() != SessionStatus.PENDING) {

                        throw new BusinessException(
                                        "Only pending sessions can be cancelled.");
                }

                session.setStatus(
                                SessionStatus.CANCELLED);

                return map(sessionRepo.save(session));
        }

        // @Override
        // public SessionResponse requestExit(
        // UUID sessionId,
        // String phoneNumber) {

        // User driver = userRepository
        // .findByPhoneNumber(phoneNumber)
        // .orElseThrow(() -> new RuntimeException("Driver not found"));

        // ParkingSession session = sessionRepo.findByIdAndDriver(
        // sessionId,
        // driver)
        // .orElseThrow(() -> new RuntimeException("Session not found"));

        // if (session.getStatus() != SessionStatus.ACTIVE) {

        // throw new ResponseStatusException(
        // HttpStatus.CONFLICT,
        // "Only active sessions can request exit");
        // }

        // session.setStatus(
        // SessionStatus.EXIT_REQUESTED);

        // session.setExitRequestedAt(
        // LocalDateTime.now());

        // return map(
        // sessionRepo.save(session));
        // }

        @Override
        public List<ParkingSessionAdminResponse> getAllSessions() {

                return sessionRepo
                                .findAllByOrderByCreatedAtDesc()
                                .stream()
                                .map(this::mapToAdminResponse)
                                .toList();
        }

        private SessionResponse map(ParkingSession s) {
                return SessionResponse.builder()
                                .id(s.getId())
                                .plateNumber(s.getPlateNumber())
                                .parkingLotId(s.getParkingLot().getId())
                                .parkingLotName(s.getParkingLot().getName())
                                .parkingLotLocation(s.getParkingLot().getLocation())
                                .hourlyRate(s.getParkingLot().getHourlyRate())
                                .entryTime(s.getEntryTime())
                                .exitTime(s.getExitTime())
                                .calculatedFee(s.getCalculatedFee())
                                .status(s.getStatus())
                                .build();

        }

        private ParkingSessionAdminResponse mapToAdminResponse(
                        ParkingSession session) {

                return ParkingSessionAdminResponse.builder()
                                .id(session.getId())
                                .plateNumber(session.getPlateNumber())
                                .driverName(session.getDriver().getFullName())
                                .driverPhoneNumber(session.getDriver().getPhoneNumber())
                                .parkingLotName(session.getParkingLot().getName())
                                .entryTime(session.getEntryTime())
                                .exitTime(session.getExitTime())
                                .calculatedFee(session.getCalculatedFee())
                                .status(session.getStatus())
                                .build();
        }
}