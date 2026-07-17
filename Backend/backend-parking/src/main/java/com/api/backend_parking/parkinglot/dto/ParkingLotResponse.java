package com.api.backend_parking.parkinglot.dto;

import lombok.Builder;
import lombok.Data;

import java.util.List;
import java.util.UUID;

@Data
@Builder
public class ParkingLotResponse {

    private UUID id;
    private String name;
    private String code;
    private String location;
    private Double latitude;
    private Double longitude;
    private Integer totalSpaces;
    private Integer availableSpaces;
    private Double hourlyRate;
    private List<String> images;
}