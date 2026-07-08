package com.api.backend_parking.auth.dto;

import com.api.backend_parking.user.model.Role;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class CreateUserRequest {
    @NotBlank(message = "Full name is required.")
    @Size(max = 100, message = "Full name must not exceed 100 characters.")
    private String fullName;

    @NotBlank(message = "Phone number is required.")
    @Size(max = 15, message = "Phone number must not exceed 15 characters.")
    private String phoneNumber;
    
    @NotBlank(message = "Password is required.")
    @Size(max = 100, message = "Password must not exceed 100 characters.")
    private String password;
    // @NotNull(message = "Role is required.")
    private Role role;

}
