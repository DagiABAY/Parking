package com.api.backend_parking.user.service;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import com.api.backend_parking.audit.model.AuditAction;
import com.api.backend_parking.audit.model.AuditEntity;
import com.api.backend_parking.audit.service.AuditService;
import com.api.backend_parking.auth.dto.CreateUserRequest;
import com.api.backend_parking.exception.BusinessException;
import com.api.backend_parking.user.model.User;
import com.api.backend_parking.user.repository.UserRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuditService auditService;
    public User createUser(CreateUserRequest request) {

        if (userRepository.existsByPhoneNumber(request.getPhoneNumber())) {
            throw new BusinessException(
                    
                    "Phone number already registered");
        }

        User user = User.builder()
                .fullName(request.getFullName())
                .phoneNumber(request.getPhoneNumber())
                .password(passwordEncoder.encode(request.getPassword()))
                .role(request.getRole())
                .build();

        return userRepository.save(user);
    }
}