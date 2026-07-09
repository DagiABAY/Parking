package com.api.backend_parking.attendant.service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Service;
import com.api.backend_parking.attendant.dto.AttendantResponse;
import com.api.backend_parking.attendant.dto.CreateAttendantRequest;
import com.api.backend_parking.attendant.model.Attendant;
import com.api.backend_parking.attendant.model.AttendantStatus;
import com.api.backend_parking.attendant.repository.AttendantRepository;
import com.api.backend_parking.audit.model.AuditAction;
import com.api.backend_parking.audit.model.AuditEntity;
import com.api.backend_parking.audit.service.AuditService;
import com.api.backend_parking.auth.dto.CreateUserRequest;
import com.api.backend_parking.exception.BusinessException;
import com.api.backend_parking.exception.ResourceNotFoundException;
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

        private final AuditService auditService;

        @Override
        public AttendantResponse create(CreateAttendantRequest request) {

                ParkingLot parkingLot = parkingLotRepository.findById(request.getParkingLotId())
                                .orElseThrow(() -> new ResourceNotFoundException("Parking lot not found"));

                if (attendantRepository.existsByEmployeeCode(request.getEmployeeCode())) {
                        throw new BusinessException("Employee code already exists.");

                }

                CreateUserRequest userRequest = new CreateUserRequest();
                userRequest.setFullName(request.getFullName());
                userRequest.setPhoneNumber(request.getPhoneNumber());
                userRequest.setPassword("123456");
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

                auditService.log(
                                AuditAction.CREATE_ATTENDANT,
                                AuditEntity.USER,
                                attendant.getId(),
                                String.format(
                                                "Create attendant '%s' Assignedto parking lot '%s'",
                                                attendant.getUser().getFullName(),
                                                parkingLot.getName()));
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
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                return map(attendant);
        }

        @Override
        public AttendantResponse changeStatus(UUID id, AttendantStatus status) {

                Attendant attendant = attendantRepository.findById(id)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                attendant.setStatus(status);
                auditService.log(
                                AuditAction.CHANGE_ATTENDANT_STATUS,
                                AuditEntity.USER,
                                attendant.getId(),
                                String.format(
                                                "Changed status of attendant '%s' to '%s'",
                                                attendant.getUser().getFullName(),
                                                status));
                return map(attendantRepository.save(attendant));
        }

        @Override
        public void delete(UUID id) {
                Attendant attendant = attendantRepository.findById(id)
                                .orElseThrow(() -> new ResourceNotFoundException("Attendant not found"));

                attendant.setStatus(AttendantStatus.INACTIVE);
                auditService.log(
                                AuditAction.CHANGE_ATTENDANT_STATUS,
                                AuditEntity.USER,
                                attendant.getId(),
                                String.format(
                                                "Changed status of attendant '%s' to 'INACTIVE'",
                                                attendant.getUser().getFullName()));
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
