package com.api.backend_parking.user.repository;


import org.springframework.data.jpa.repository.JpaRepository;

import com.api.backend_parking.user.model.Role;
import com.api.backend_parking.user.model.User;

import java.util.Optional;
import java.util.UUID;

public interface UserRepository extends JpaRepository<User, UUID> {
    Optional<User> findByPhoneNumber(String phoneNumber);
    boolean existsByPhoneNumber(String phoneNumber);
    long countByRole(Role role);
}