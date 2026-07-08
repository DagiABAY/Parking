package com.api.backend_parking.report.service;

import java.time.LocalDate;
import java.time.LocalDateTime;

import org.springframework.stereotype.Service;

import com.api.backend_parking.report.dto.SessionReportResponse;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.session.repository.ParkingSessionRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class SessionReportServiceImpl
        implements SessionReportService {

    private final ParkingSessionRepository sessionRepository;

    @Override
    public SessionReportResponse getSessionReport() {

        LocalDate today = LocalDate.now();

        LocalDateTime start = today.atStartOfDay();

        LocalDateTime end = today.plusDays(1)
                .atStartOfDay();

        return SessionReportResponse.builder()

                .totalSessions(
                        sessionRepository.count())

                .todaySessions(
                        sessionRepository.countByCreatedAtBetween(
                                start,
                                end))

                .activeSessions(
                        sessionRepository.countByStatus(
                                SessionStatus.ACTIVE))

                .completedSessions(
                        sessionRepository.countByStatus(
                                SessionStatus.COMPLETED))

                .cancelledSessions(
                        sessionRepository.countByStatus(
                                SessionStatus.CANCELLED))

                .averageParkingDurationMinutes(
                        round(sessionRepository.getAverageDurationMinutes(
                                SessionStatus.COMPLETED.name())))

                .build();
    }

    private Double round(Double value) {

        if (value == null) {
            return 0.0;
        }

        return Math.round(value * 100.0) / 100.0;
    }
}