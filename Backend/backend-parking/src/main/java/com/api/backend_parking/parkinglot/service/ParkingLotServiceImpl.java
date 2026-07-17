package com.api.backend_parking.parkinglot.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import com.api.backend_parking.audit.model.AuditAction;
import com.api.backend_parking.audit.model.AuditEntity;
import com.api.backend_parking.audit.service.AuditService;
import com.api.backend_parking.exception.ResourceNotFoundException;
import com.api.backend_parking.parkinglot.dto.CreateParkingLotRequest;
import com.api.backend_parking.parkinglot.dto.ParkingLotResponse;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.parkinglot.util.ParkingLotCodeGenerator;

import io.jsonwebtoken.lang.Collections;

import java.util.List;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Stream;

@Service
@RequiredArgsConstructor
public class ParkingLotServiceImpl implements ParkingLotService {

    private final ParkingLotRepository repository;

    private final ParkingLotCodeGenerator codeGenerator;

    private final AuditService auditService;

    @Override
    public ParkingLotResponse create(CreateParkingLotRequest request) {
        List<String> images = request.getImages() == null
                ? Collections.emptyList()
                : request.getImages();

        ParkingLot lot = ParkingLot.builder()
                .name(request.getName())
                .location(request.getLocation())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .totalSpaces(request.getTotalSpaces())
                .availableSpaces(request.getTotalSpaces())
                .hourlyRate(request.getHourlyRate())
                .code(codeGenerator.generate())
                .imageUrl1(images.size() > 0 ? images.get(0) : null)
                .imageUrl2(images.size() > 1 ? images.get(1) : null)
                .imageUrl3(images.size() > 2 ? images.get(2) : null)
                .build();

        ParkingLot saved = repository.save(lot);

        auditService.log(
                AuditAction.CREATE_PARKING_LOT,
                AuditEntity.PARKING_LOT,
                saved.getId(),
                String.format(
                        "Created parking lot '%s'",
                        saved.getName()));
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
                .code(lot.getCode())
                .location(lot.getLocation())
                .latitude(lot.getLatitude())
                .longitude(lot.getLongitude())
                .totalSpaces(lot.getTotalSpaces())
                .availableSpaces(lot.getAvailableSpaces())
                .images(
                        Stream.of(
                                lot.getImageUrl1(),
                                lot.getImageUrl2(),
                                lot.getImageUrl3())
                                .filter(Objects::nonNull)
                                .filter(s -> !s.isBlank())
                                .toList())
                .hourlyRate(lot.getHourlyRate())
                .build();
    }
}