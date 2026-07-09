package com.api.backend_parking.auth.controller;

import com.api.backend_parking.auth.dto.*;
import com.api.backend_parking.exception.UnauthorizedOperationException;
import com.api.backend_parking.security.JwtService;
import com.api.backend_parking.user.model.Role;
import com.api.backend_parking.user.model.User;
import com.api.backend_parking.user.repository.UserRepository;
import com.api.backend_parking.user.service.UserService;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@CrossOrigin(origins = "*", allowedHeaders = "*")
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

        private final UserRepository userRepository;
        private final UserService userService;

        private final JwtService jwtService;
        private final AuthenticationManager authenticationManager;

        @PostMapping("/register")
        public ResponseEntity<AuthResponse> register(@Valid @RequestBody CreateUserRequest request) {

                request.setRole(Role.DRIVER);
                User user = userService.createUser(
                                request);

                return ResponseEntity.status(HttpStatus.CREATED)
                                .body(new AuthResponse(
                                                jwtService.generateAccessToken(user),
                                                jwtService.generateRefreshToken(user)));
        }

        @Operation(summary = "User Login", description = "Authenticates a user and returns access and refresh tokens.")
        @ApiResponses({
                        @ApiResponse(responseCode = "200", description = "Login successful"),
                        @ApiResponse(responseCode = "401", description = "Invalid credentials")
        })
        @PostMapping("/login")
        public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request) {
                System.out.println("LOGIN CONTROLLER");

                try {
                        authenticationManager.authenticate(
                                        new UsernamePasswordAuthenticationToken(request.getPhoneNumber(),
                                                        request.getPassword()));
                } catch (BadCredentialsException ex) {
                        throw new UnauthorizedOperationException("Invalid credentials");
                }

                User user = userRepository.findByPhoneNumber(request.getPhoneNumber())
                                .orElseThrow(() -> new UnauthorizedOperationException("Invalid credentials"));

                return ResponseEntity.ok(new AuthResponse(
                                jwtService.generateAccessToken(user),
                                jwtService.generateRefreshToken(user)));
        }
}