# Software Requirements Specification — Meeting Room Booking (Sample)

> Sample SRS for testing `/requirements-to-stories`. It contains intentional ambiguities; the answer key is in `EXPECTED-FINDINGS.md` (do not give that file to the skill).

## 0. Document Control

| Field | Value |
|---|---|
| Customer | Example Co., Ltd. |
| Project code | PRJ-DEMO |
| Version | 0.3 |
| Status | In Review |
| Author (SA) | Demo SA |

## 1. Overview

### 1.2 Business Objectives

| ID | Objective | Success Metric | Target |
|---|---|---|---|
| BO-001 | Reduce time spent booking rooms | Avg. minutes per booking | < 1 min |
| BO-002 | Reduce no-show room occupancy | % of bookings released unused | < 5% |

### 1.3 Scope
**In scope:** room search, booking, cancellation, check-in, admin room management.
**Out of scope:** catering orders, visitor registration, native mobile apps.

## 2. Actors

| ID | Actor | Description | # Users | Channel |
|---|---|---|---|---|
| ACT-001 | Employee | Books and cancels rooms | 800 | Web, mobile web |
| ACT-002 | Facility Admin | Manages rooms and policies | 5 | Web |

## 3. Functional Requirements

| ID | Requirement | Actor | Priority | Related Rules | Status |
|---|---|---|---|---|---|
| FR-001 | The system shall let an employee search available rooms by date, time range, and minimum capacity. | ACT-001 | M | — | Approved |
| FR-002 | The system shall let an employee book an available room for a selected time slot. | ACT-001 | M | BRL-001, BRL-002 | Approved |
| FR-003 | The system shall let an employee cancel their own future booking. | ACT-001 | M | BRL-003 | Approved |
| FR-004 | The system shall let an employee check in to a booking and automatically release the room if nobody checks in. | ACT-001 | M | BRL-004 | Approved |
| FR-005 | The system shall let a facility admin create, edit, and deactivate rooms (name, floor, capacity, equipment etc.). | ACT-002 | M | — | Approved |
| FR-006 | The system should send a reminder before the meeting. | ACT-001 | S | — | Approved |
## 4. Business Rules

| ID | Rule | Applies to | Example |
|---|---|---|---|
| BRL-001 | A single booking cannot exceed 4 hours. | FR-002 | 09:00–13:30 is rejected |
| BRL-002 | A room cannot have overlapping bookings. | FR-002 | 10:00–11:00 blocks 10:30–11:30 |
| BRL-003 | Cancellation is allowed until shortly before the start time. | FR-003 | — |
| BRL-004 | If nobody checks in within 15 minutes after start, the booking is released. | FR-004 | Start 10:00, no check-in by 10:15 → released |
## 5. Non-Functional Requirements

| ID | Category | Requirement | Target | Verification | Priority |
|---|---|---|---|---|---|
| NFR-PERF-001 | Performance | Room search response time | p95 < 800 ms at 100 concurrent users | Load test | M |
| NFR-SEC-001 | Security – AuthN | Login via company SSO | Azure AD (Entra ID) SSO | Config review | M |
| NFR-SEC-002 | Security – AuthZ | Employees manage only their own bookings; admins manage rooms | Role-based | Automated authz tests | M |
| NFR-SEC-004 | Security – Audit | Booking and room changes are logged | user, timestamp, before/after; 1-year retention | Log inspection | M |
| NFR-USA-001 | Usability | The booking screen must be user-friendly | — | — | S |
## 6. Data Requirements

| ID | Entity | Key Attributes | Classification | Retention |
|---|---|---|---|---|
| DATA-001 | Booking | id, room_id, employee_id, start, end, status, checked_in_at | Internal | 2 years |
| DATA-002 | Room | id, name, floor, capacity, equipment, active | Internal | Indefinite |

## 7. Integrations

| ID | System | Direction | Protocol | Auth |
|---|---|---|---|---|
| INT-001 | Microsoft Entra ID | In | OIDC | OAuth 2.0 |
