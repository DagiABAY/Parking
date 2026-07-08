package com.api.backend_parking.report.service;

import java.util.List;

import org.springframework.stereotype.Service;

import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.payment.model.PaymentStatus;
import com.api.backend_parking.payment.repository.PaymentRepository;
import com.api.backend_parking.report.dto.ParkingLotPerformanceResponse;
import com.api.backend_parking.session.model.SessionStatus;
import com.api.backend_parking.session.repository.ParkingSessionRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class ParkingLotPerformanceServiceImpl 
        implements ParkingLotPerformanceService {


    private final ParkingLotRepository parkingLotRepository;
    private final ParkingSessionRepository sessionRepository;
    private final PaymentRepository paymentRepository;


    @Override
    public List<ParkingLotPerformanceResponse> getParkingLotPerformance() {


        return parkingLotRepository.findAll()
                .stream()
                .map(lot -> {


                    long totalSessions =
                            sessionRepository.countByParkingLotId(
                                    lot.getId());


                    long completedSessions =
                            sessionRepository.countByParkingLotIdAndStatus(
                                    lot.getId(),
                                    SessionStatus.COMPLETED);


                    long activeSessions =
                            sessionRepository.countByParkingLotIdAndStatus(
                                    lot.getId(),
                                    SessionStatus.ACTIVE);


                    int occupied =
                            lot.getTotalSpaces()
                            -
                            lot.getAvailableSpaces();


                    double occupancy =
                            lot.getTotalSpaces() == 0
                            ? 0
                            : occupied * 100.0 / lot.getTotalSpaces();



                    Double revenue =
                            paymentRepository.getRevenueByParkingLot(
                                    PaymentStatus.PAID,
                                    lot.getId());



                    return ParkingLotPerformanceResponse.builder()
                            .parkingLotId(lot.getId())
                            .parkingLotName(lot.getName())
                            .totalSpaces(lot.getTotalSpaces())
                            .currentOccupancy(occupied)
                            .occupancyPercentage(occupancy)
                            .totalSessions(totalSessions)
                            .completedSessions(completedSessions)
                            .activeSessions(activeSessions)
                            .totalRevenue(revenue)
                            .build();

                })
                .toList();
    }
}