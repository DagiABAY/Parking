package com.api.backend_parking.parkinglot.dto;

import lombok.Data;

@Data
public class CreateParkingLotRequest {

    private String name;
    private String location;
    private Double latitude;
    private Double longitude;
    private Integer totalSpaces;
    private Double hourlyRate;
}