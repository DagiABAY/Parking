# Smart Parking System (Version 1) – Functional Requirement Document

## 1. Project Overview

The Smart Parking System is a digital parking management platform that allows drivers, parking attendants, and administrators to manage the entire parking process through web and mobile applications.

The system is designed to eliminate manual parking operations by providing QR code-based parking, secure authentication, parking management, payment processing, and parking history.

The project consists of:

* Spring Boot Backend API
* Driver Mobile Application
* Attendant Mobile Application
* Admin Web Dashboard

---

# 2. System Roles

## Administrator

The administrator manages the overall parking system.

Responsibilities:

* Manage parking lots
* Register attendants
* Assign attendants to parking lots
* Monitor parking operations
* View parking sessions
* View payment information

---

## Attendant

The attendant manages parking operations only for the assigned parking lot.

Responsibilities:

* View pending parking requests
* Approve driver entry
* Reject parking requests
* View paid vehicles
* Verify vehicle before exit
* Confirm vehicle exit

---

## Driver

The driver uses the mobile application.

Responsibilities:

* Register and login
* Scan parking QR code
* Request parking
* Cancel parking request before approval
* View current parking session
* View parking history
* View current parking fee
* Pay parking fee
* Leave the parking after payment

---

# 3. Overall Parking Flow

## Step 1 – Driver Arrives

The driver arrives at the parking area.

Each parking lot has a QR code.

The driver scans the QR code using the mobile application.

---

## Step 2 – Parking Request

After scanning:

* The parking lot is identified.
* The driver enters the vehicle plate number.
* The parking request is submitted.

A Parking Session is created with:

* Driver
* Parking Lot
* Plate Number
* Status = PENDING

---

## Step 3 – Attendant Approval

The assigned attendant receives the pending request.

The attendant verifies:

* Vehicle plate number
* Vehicle arrival

The attendant can:

* Approve
* Reject

If approved:

* Status becomes ACTIVE
* Entry time is recorded
* Available parking spaces decrease by one

If rejected:

* Status becomes REJECTED

---

## Step 4 – Parking

While the vehicle is parked:

The driver can view:

* Parking lot
* Entry time
* Parking duration
* Hourly rate
* Current parking fee

The parking fee is calculated dynamically based on the current parking duration.

---

## Step 5 – Payment

When the driver wants to leave:

The driver selects **Pay & Leave**.

The system:

* Recalculates the latest parking fee
* Displays a payment confirmation screen
* Processes the payment

A Payment record is created.

Payment Status becomes:

PAID

The Parking Session remains ACTIVE until the vehicle physically exits.

---

## Step 6 – Exit Confirmation

The attendant opens the list of paid vehicles.

The attendant verifies:

* Vehicle
* Plate number
* Payment

After verification:

* Parking Session becomes COMPLETED
* Exit time is recorded
* Final parking fee is stored
* Available parking spaces increase by one

The parking session is now closed.

---

# 4. Parking Session Lifecycle

```
PENDING

│

├────────► REJECTED

│

├────────► CANCELLED

│

▼

ACTIVE

│

▼

COMPLETED
```

---

# 5. Payment Lifecycle

```
PENDING

│

▼

PAID

│

├────────► FAILED

│

└────────► CANCELLED
```

(Current implementation simulates successful payment.)

---

# 6. Database Relationships

## User

Represents every authenticated user.

Relationship:

* One User can be one Driver.
* One User can be one Attendant.
* One User has one Role.

---

## Parking Lot

Represents a parking location.

Relationship:

* One Parking Lot has many Parking Sessions.
* One Parking Lot has many Attendants.

---

## Attendant

Represents a parking employee.

Relationship:

* One Attendant belongs to one Parking Lot.
* Multiple Attendants may belong to the same Parking Lot.

---

## Parking Session

Represents one parking activity.

Relationship:

* Belongs to one Driver.
* Belongs to one Parking Lot.
* Has one Payment.

---

## Payment

Represents the payment for a parking session.

Relationship:

* One Payment belongs to one Parking Session.

---

# 7. Entity Relationships

```
User
 │
 ├───────────────┐
 │               │
 │               │
 ▼               ▼
Driver      Attendant
                │
                │
                ▼
          Parking Lot
                │
                │
                ▼
        Parking Session
                │
                │
                ▼
             Payment
```

---

# 8. Modules Completed

## Authentication Module

* JWT Authentication
* Login
* Registration
* Role-based Authorization

---

## Parking Lot Module

* Create Parking Lot
* Update Parking Lot
* Delete Parking Lot
* View Parking Lots
* Find Parking Lot by QR/Parking Code

---

## Attendant Module

* Register Attendant
* Assign Attendant to Parking Lot

---

## Driver Module

* Parking Request
* Cancel Request
* Current Parking
* Parking History
* Payment Preview
* Pay & Leave

---

## Parking Session Module

* Approve Entry
* Reject Entry
* Complete Parking
* Dynamic Fee Calculation

---

## Payment Module

* Payment Preview
* Payment Record Creation
* Payment Status Management
* Paid Vehicle Listing
* Exit Confirmation

---

# 9. Current System Status

The backend Version 1 is functionally complete.

The system currently supports:

* Secure authentication
* QR-based parking requests
* Parking approval workflow
* Parking fee calculation
* Payment processing (simulated)
* Exit confirmation
* Parking history
* Role-based access control

The backend is now ready for frontend development and future enhancements such as real payment gateway integration, reservation management, push notifications, analytics, and AI-assisted parking features.
