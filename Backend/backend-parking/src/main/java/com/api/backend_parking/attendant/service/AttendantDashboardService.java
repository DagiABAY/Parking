package com.api.backend_parking.attendant.service;

import com.api.backend_parking.attendant.dto.AttendantDashboardResponse;

public interface AttendantDashboardService {

    AttendantDashboardResponse getDashboard(String phoneNumber);

}