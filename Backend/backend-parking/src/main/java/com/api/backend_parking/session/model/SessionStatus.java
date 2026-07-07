package com.api.backend_parking.session.model;

public enum SessionStatus {
    PENDING,   // after QR scan
    ACTIVE,    // approved by attendant
    // EXIT_REQUESTED, // exit requested by driver 
    COMPLETED, // exited 
    REJECTED,  // rejected by attendant
    CANCELLED  // cancelled by driver
}