package com.api.backend_parking.parkinglot.dto;

import java.util.List;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class CreateParkingLotRequest {

    @NotBlank(message = "Name is required.")
    @Size(min = 3, max = 100,
            message = "Name must be between 3 and 100 characters.")
    private String name;

    @NotBlank(message = "Location is required.")
    @Size(max = 255,
            message = "Location must not exceed 255 characters.")
    private String location;

    @NotNull(message = "Latitude is required.")
    @DecimalMin(value = "-90.0", message = "Latitude must be between -90 and 90.")
    @DecimalMax(value = "90.0", message = "Latitude must be between -90 and 90.")
    private Double latitude;

    @NotNull(message = "Longitude is required.")
    @DecimalMin(value = "-180.0", message = "Longitude must be between -180 and 180.")
    @DecimalMax(value = "180.0", message = "Longitude must be between -180 and 180.")
    private Double longitude;

    @NotNull(message = "Total spaces is required.")
    @Positive(message = "Total spaces must be greater than zero.")
    private Integer totalSpaces;

    @NotNull(message = "Hourly rate is required.")
    @Positive(message = "Hourly rate must be greater than zero.")
    private Double hourlyRate;


    private List<String> images;
}