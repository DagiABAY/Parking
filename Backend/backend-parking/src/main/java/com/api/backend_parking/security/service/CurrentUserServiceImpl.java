package com.api.backend_parking.security.service;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import com.api.backend_parking.exception.ResourceNotFoundException;
import com.api.backend_parking.exception.UnauthorizedOperationException;
import com.api.backend_parking.user.model.User;
import com.api.backend_parking.user.repository.UserRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class CurrentUserServiceImpl implements CurrentUserService {

    private final UserRepository userRepository;

    @Override
    public User getCurrentUser() {

        String username = getCurrentUsername();

        return userRepository.findByPhoneNumber(username)
                .orElseThrow(() -> new UnauthorizedOperationException("Authenticated user not found."));
    }

    @Override
    public String getCurrentUsername() {

        Authentication authentication = SecurityContextHolder
                .getContext()
                .getAuthentication();

        if (authentication == null
                || !authentication.isAuthenticated()
                || authentication.getPrincipal().equals("anonymousUser")) {

            throw new UnauthorizedOperationException("No authenticated user.");
        }

        return authentication.getName();
    }

}