package com.api.backend_parking.parkinglot.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import com.api.backend_parking.exception.ResourceNotFoundException;
import com.api.backend_parking.parkinglot.dto.CreateParkingLotRequest;
import com.api.backend_parking.parkinglot.dto.ParkingLotResponse;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.parkinglot.util.ParkingLotCodeGenerator;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ParkingLotServiceImpl implements ParkingLotService {

    private final ParkingLotRepository repository;
    private final ParkingLotCodeGenerator codeGenerator;

    @Override
    public ParkingLotResponse create(CreateParkingLotRequest request) {

        ParkingLot lot = ParkingLot.builder()
                .name(request.getName())
                .location(request.getLocation())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .totalSpaces(request.getTotalSpaces())
                .availableSpaces(request.getTotalSpaces())
                .hourlyRate(request.getHourlyRate())
                .code(codeGenerator.generate())
                .build();

        ParkingLot saved = repository.save(lot);

        return mapToResponse(saved);
    }

    @Override
    public List<ParkingLotResponse> getAll() {
        return repository.findAll()
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    public ParkingLotResponse getById(UUID id) {
        ParkingLot lot = repository.findById(id)
                    .orElseThrow(() -> new ResourceNotFoundException("Parking lot not found"));
        return mapToResponse(lot);
    }

    @Override
    public ParkingLotResponse getByCode(String code) {
        ParkingLot lot = repository.findByCode(code)
                    .orElseThrow(() -> new ResourceNotFoundException("Parking lot not found"));

        return mapToResponse(lot);
    }

    private ParkingLotResponse mapToResponse(ParkingLot lot) {
        return ParkingLotResponse.builder()
                .id(lot.getId())
                .name(lot.getName())
                .location(lot.getLocation())
                .latitude(lot.getLatitude())
                .longitude(lot.getLongitude())
                .totalSpaces(lot.getTotalSpaces())
                .availableSpaces(lot.getAvailableSpaces())
                .hourlyRate(lot.getHourlyRate())
                .build();
    }
}