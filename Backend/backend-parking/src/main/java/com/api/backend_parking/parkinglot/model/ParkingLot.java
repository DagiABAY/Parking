package com.api.backend_parking.parkinglot.model;

import jakarta.persistence.*;
import lombok.*;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.common.BaseEntity;

@Entity
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ParkingLot extends BaseEntity{

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private String name;

    private String location;

    private Double latitude;

    private Double longitude;

    private Integer totalSpaces;

    private Integer availableSpaces;

    private Double hourlyRate;
    @Column(unique = true)
    private String code;

    @OneToMany(mappedBy = "parkingLot")
    private List<Attendant> attendants = new ArrayList<>();


    @Column(name = "image_url_1", length = 1000)
private String imageUrl1;

@Column(name = "image_url_2", length = 1000)
private String imageUrl2;

@Column(name = "image_url_3", length = 1000)
private String imageUrl3;

}