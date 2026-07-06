package com.api.backend_parking.attendant.repository;


import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.user.model.User;

public interface AttendantRepository extends JpaRepository<Attendant, UUID> {

    Optional<Attendant> findByUser(User user);

    boolean existsByEmployeeCode(String employeeCode);

    List<Attendant> findByParkingLotId(UUID parkingLotId);
    Optional<Attendant> findByUserPhoneNumber(String phoneNumber);
}