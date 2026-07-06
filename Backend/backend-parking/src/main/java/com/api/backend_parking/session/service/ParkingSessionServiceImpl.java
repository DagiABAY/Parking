package com.api.backend_parking.session.service;

import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.attendant.repository.AttendantRepository;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.session.dto.CreateSessionRequest;
import com.api.backend_parking.session.dto.SessionResponse;
import com.api.backend_parking.session.model.ParkingSession;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.session.repository.ParkingSessionRepository;
import lombok.RequiredArgsConstructor;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ParkingSessionServiceImpl implements ParkingSessionService {

    private final ParkingSessionRepository sessionRepo;
    private final ParkingLotRepository lotRepo;
    private final AttendantRepository attendantRepository;

    @Override
    public SessionResponse createEntryRequest(CreateSessionRequest request) {

        ParkingLot lot = lotRepo.findById(request.getParkingLotId())
                .orElseThrow(() -> new RuntimeException("Parking lot not found"));

        ParkingSession session = ParkingSession.builder()
                .parkingLot(lot)
                .plateNumber(request.getPlateNumber())
                .status(SessionStatus.PENDING)
                .build();

        ParkingSession saved = sessionRepo.save(session);

        return map(saved);
    }

    @Override
    public SessionResponse approveEntry(UUID sessionId, String phoneNumber) {

        Attendant attendant = attendantRepository
                .findByUserPhoneNumber(phoneNumber)
                .orElseThrow(() -> new RuntimeException("Attendant not found"));

        ParkingSession session = sessionRepo.findById(sessionId)
                .orElseThrow(() -> new RuntimeException("Session not found"));

        if (!session.getParkingLot().getId()
                .equals(attendant.getParkingLot().getId())) {

            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "You are not assigned to this parking lot.");
        }
        ParkingLot lot = session.getParkingLot();

        if (lot.getAvailableSpaces() <= 0) {
            throw new RuntimeException("No available spaces");
        }

        session.setStatus(SessionStatus.ACTIVE);
        session.setEntryTime(LocalDateTime.now());

        lot.setAvailableSpaces(lot.getAvailableSpaces() - 1);

        sessionRepo.save(session);
        lotRepo.save(lot);

        return map(session);
    }

    @Override
    public SessionResponse rejectEntry(UUID sessionId, String phoneNumber) {

        Attendant attendant = attendantRepository
                .findByUserPhoneNumber(phoneNumber)
                .orElseThrow(() -> new RuntimeException("Attendant not found"));

        ParkingSession session = sessionRepo.findById(sessionId)
                .orElseThrow(() -> new RuntimeException("Session not found"));

        if (!session.getParkingLot().getId()
                .equals(attendant.getParkingLot().getId())) {

            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "You are not assigned to this parking lot.");
        }
        session.setStatus(SessionStatus.REJECTED);

        return map(sessionRepo.save(session));
    }

    @Override
    public SessionResponse exit(UUID sessionId, String phoneNumber) {

        Attendant attendant = attendantRepository
                .findByUserPhoneNumber(phoneNumber)
                .orElseThrow(() -> new RuntimeException("Attendant not found"));

        ParkingSession session = sessionRepo.findById(sessionId)
                .orElseThrow(() -> new RuntimeException("Session not found"));

        if (!session.getParkingLot().getId()
                .equals(attendant.getParkingLot().getId())) {

            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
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
                .orElseThrow(() -> new RuntimeException("Attendant not found"));

        return sessionRepo.findByStatusAndParkingLotId(SessionStatus.PENDING, attendant.getParkingLot().getId())
                .stream()
                .map(this::map)
                .toList();
    }

    @Override
    public List<SessionResponse> getAllSessions(String phoneNumber) {
        Attendant attendant = attendantRepository
                .findByUserPhoneNumber(phoneNumber)
                .orElseThrow(() -> new RuntimeException("Attendant not found"));

        return sessionRepo.findByParkingLotId(attendant.getParkingLot().getId())
                .stream()
                .map(this::map)
                .toList();
    }

    private SessionResponse map(ParkingSession s) {
        return SessionResponse.builder()
                .id(s.getId())
                .plateNumber(s.getPlateNumber())
                .parkingLotId(s.getParkingLot().getId())
                .entryTime(s.getEntryTime())
                .exitTime(s.getExitTime())
                .calculatedFee(s.getCalculatedFee())
                .status(s.getStatus())
                .build();
    }
}