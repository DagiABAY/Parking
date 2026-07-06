package com.api.backend_parking.attendant.service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import com.api.backend_parking.attendant.dto.AttendantResponse;
import com.api.backend_parking.attendant.dto.CreateAttendantRequest;
import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.attendant.model.AttendantStatus;
import com.api.backend_parking.attendant.repository.AttendantRepository;
import com.api.backend_parking.auth.dto.CreateUserRequest;
import com.api.backend_parking.parkinglot.dto.ParkingLotResponse;
import com.api.backend_parking.parkinglot.model.ParkingLot;
import com.api.backend_parking.parkinglot.repository.ParkingLotRepository;
import com.api.backend_parking.user.model.Role;
import com.api.backend_parking.user.model.User;
import com.api.backend_parking.user.service.UserService;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class AttendantServiceImpl implements AttendantService {

    private final AttendantRepository attendantRepository;

    private final ParkingLotRepository parkingLotRepository;

    private final UserService userService;

    @Override
    public AttendantResponse create(CreateAttendantRequest request) {

        ParkingLot parkingLot = parkingLotRepository.findById(request.getParkingLotId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Parking lot not found"));

        if (attendantRepository.existsByEmployeeCode(request.getEmployeeCode())) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Employee code already exists");
        }

        CreateUserRequest userRequest = new CreateUserRequest();
        userRequest.setFullName(request.getFullName());
        userRequest.setPhoneNumber(request.getPhoneNumber());
        userRequest.setPassword(request.getPassword());
        userRequest.setRole(Role.ATTENDANT);

        User user = userService.createUser(userRequest);

        Attendant attendant = Attendant.builder()
                .user(user)
                .parkingLot(parkingLot)
                .employeeCode(request.getEmployeeCode())
                .status(AttendantStatus.ACTIVE)
                .assignedAt(LocalDateTime.now())
                .build();

        attendant = attendantRepository.save(attendant);

        return map(attendant);
    }

    @Override
    public List<AttendantResponse> getAll() {

        return attendantRepository.findAll()
                .stream()
                .map(this::map)
                .toList();
    }

    @Override
    public AttendantResponse getById(UUID id) {
        Attendant attendant = attendantRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Attendant not found"));

        return map(attendant);
    }

    @Override
    public AttendantResponse changeStatus(UUID id, AttendantStatus status) {

        Attendant attendant = attendantRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Attendant not found"));

        attendant.setStatus(status);

        return map(attendantRepository.save(attendant));
    }

    @Override
    public void delete(UUID id) {
        Attendant attendant = attendantRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Attendant not found"));

        attendant.setStatus(AttendantStatus.INACTIVE);

        attendantRepository.save(attendant);
    }

    private AttendantResponse map(Attendant attendant) {

        return AttendantResponse.builder()
                .id(attendant.getId())
                .userId(attendant.getUser().getId())
                .fullName(attendant.getUser().getFullName())
                .phoneNumber(attendant.getUser().getPhoneNumber())
                .employeeCode(attendant.getEmployeeCode())
                .parkingLotId(attendant.getParkingLot().getId())
                .parkingLotName(attendant.getParkingLot().getName())
                .status(attendant.getStatus())
                .assignedAt(attendant.getAssignedAt())
                .build();
    }
}
