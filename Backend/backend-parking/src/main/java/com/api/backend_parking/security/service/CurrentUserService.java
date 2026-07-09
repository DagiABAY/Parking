package com.api.backend_parking.security.service;


import com.api.backend_parking.user.model.User;

public interface CurrentUserService {

    User getCurrentUser();

    String getCurrentUsername();

}