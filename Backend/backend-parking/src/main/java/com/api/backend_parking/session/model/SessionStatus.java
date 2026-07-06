package com.api.backend_parking.session.model;

public enum SessionStatus {
    PENDING,   // after QR scan
    ACTIVE,    // approved by attendant
    COMPLETED, // exited
    REJECTED
}