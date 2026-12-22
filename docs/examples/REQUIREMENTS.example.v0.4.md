# Software Requirements Specification — Meeting Room Booking (Sample)

> Sample SRS v0.4 for testing a `/requirements-to-stories` **re-run after a change request**. The answer key is in `EXPECTED-FINDINGS-CR.md` (do not give that file to the skill).

## 0. Document Control

| Field | Value |
|---|---|
| Customer | Example Co., Ltd. |
| Project code | PRJ-DEMO |
| Version | 0.4 |
| Status | Approved |
| Author (SA) | Demo SA |
| Customer approver | Facility Manager, Example Co. |
| Approved date | 2026-11-30 |

### Change Log

| Version | Date | Author | Change | Change Request ID |
|---|---|---|---|---|
| 0.3 | 2026-11-20 | Demo SA | Review draft | — |
| 0.4 | 2026-11-30 | Demo SA | BRL-003 cut-off defined (answers Q-001). BRL-001 maximum reduced from 4 h to 3 h. FR-005 attribute list completed. New BRL-005 for deactivating rooms (answers Q-006). FR-006 reminders removed from this release. New FR-007 admin daily booking view. | CR-001 |

## 1. Overview

### 1.2 Business Objectives

| ID | Objective | Success Metric | Target |
|---|---|---|---|
| BO-001 | Reduce time spent booking rooms | Avg. minutes per booking | < 1 min |
| BO-002 | Reduce no-show room occupancy | % of bookings released unused | < 5% |

### 1.3 Scope
**In scope:** room search, booking, cancellation, check-in, admin room management, admin daily booking view.
**Out of scope:** catering orders, visitor registration, native mobile apps, meeting reminders (moved to a later release by CR-001).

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
| FR-005 | The system shall let a facility admin create, edit, and deactivate rooms with these attributes: name (required, unique), floor (required), capacity (required, integer 1–50), equipment (zero or more of: TV, whiteboard, video conference). | ACT-002 | M | BRL-005 | Approved |
| FR-006 | ~~The system should send a reminder before the meeting.~~ | ACT-001 | — | — | Deprecated (CR-001) |
| FR-007 | The system shall let a facility admin view all bookings of a selected room for a selected date, showing time, booker name, and status. | ACT-002 | M | — | Approved |

## 4. Business Rules

| ID | Rule | Applies to | Example |
|---|---|---|---|
| BRL-001 | A single booking cannot exceed 3 hours. | FR-002 | 09:00–12:30 is rejected; 09:00–12:00 is accepted |
| BRL-002 | A room cannot have overlapping bookings. | FR-002 | 10:00–11:00 blocks 10:30–11:30 |
| BRL-003 | Cancellation is allowed until 30 minutes before the start time. After that, cancellation is rejected. | FR-003 | Start 14:00: cancel at 13:30 accepted, at 13:31 rejected |
| BRL-004 | If nobody checks in within 15 minutes after start, the booking is released. | FR-004 | Start 10:00, no check-in by 10:15 → released |
| BRL-005 | A room cannot be deactivated while it has future bookings; the admin is shown how many future bookings block it. | FR-005 | Room with 2 future bookings → deactivation rejected, "2 future bookings" shown |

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
