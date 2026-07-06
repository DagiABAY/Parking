package com.api.backend_parking.auth.dto;
import com.api.backend_parking.user.model.Role;

import lombok.Data;

@Data
public class CreateUserRequest  {
    private String fullName;
    private String phoneNumber;
    private String password;
        private Role role;

}
