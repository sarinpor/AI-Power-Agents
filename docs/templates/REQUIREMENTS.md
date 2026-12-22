# Software Requirements Specification — {{Project Name}}

> **How to use this template**
> - Keep every ID stable. Never renumber; mark removed items `Deprecated` instead.
> - One requirement = one testable statement. Split anything with "and" / "or" into separate IDs.
> - Avoid vague words (fast, easy, user-friendly, secure, flexible, etc.). State a measurable value instead.
> - This file is the input to the `/requirements-to-stories` skill. Items without IDs are ignored.

---

## 0. Document Control

| Field | Value |
|---|---|
| Customer | {{Customer name}} |
| Project code | {{PRJ-XXX}} |
| Version | 0.1 |
| Status | Draft / In Review / **Approved** |
| Author (SA) | {{Your name}} |
| Customer approver | {{Name, role}} |
| Approved date | {{YYYY-MM-DD}} |

### Change Log

| Version | Date | Author | Change | Change Request ID |
|---|---|---|---|---|
| 0.1 | YYYY-MM-DD | | Initial draft | — |

---

## 1. Overview

### 1.1 Background & Problem Statement
{{What problem exists today, who feels it, and what it costs.}}

### 1.2 Business Objectives

| ID | Objective | Success Metric (KPI) | Target |
|---|---|---|---|
| BO-001 | {{e.g. Reduce manual booking effort}} | {{Avg. minutes per booking}} | {{< 1 min}} |

### 1.3 Scope

**In scope**
- {{Capability}}

**Out of scope** (explicitly not delivered — protects both sides)
- {{Capability}}

---

## 2. Stakeholders & Actors

| ID | Actor / Role | Description | Est. # of Users | Access Channel |
|---|---|---|---|---|
| ACT-001 | {{e.g. Employee}} | {{Books rooms}} | {{500}} | {{Web, Mobile web}} |
| ACT-002 | {{e.g. Admin}} | | | |

---

## 3. Functional Requirements

> Format: **The system shall** \<do something\> **for** \<actor\> **when** \<condition\>.
> Priority uses MoSCoW: **M**ust / **S**hould / **C**ould / **W**on't (this release).

| ID | Requirement | Actor | Priority | Source | Related Rules | Status |
|---|---|---|---|---|---|---|
| FR-001 | The system shall … | ACT-001 | M | {{Workshop 2026-11-30}} | BRL-001 | Approved |
| FR-002 | | | | | | |

### 3.x Detail (optional, for complex FRs)

#### FR-001 — {{Short title}}
- **Preconditions:** {{…}}
- **Main flow:**
  1. {{…}}
- **Alternative / exception flows:**
  - {{E1: …}}
- **Postconditions:** {{…}}
- **Input fields & validation:**

  | Field | Type | Required | Rule / Format | Example |
  |---|---|---|---|---|
  | | | | | |

- **Customer acceptance note:** {{How the customer will judge this is "done"}}

---

## 4. Business Rules

| ID | Rule | Applies to | Example |
|---|---|---|---|
| BRL-001 | {{e.g. A booking cannot exceed 4 hours}} | FR-001 | {{09:00–13:30 is rejected}} |

---

## 5. Non-Functional Requirements

> Every NFR must have a **measurable target** and a **verification method**.

| ID | Category | Requirement | Target / Threshold | Verification Method | Priority |
|---|---|---|---|---|---|
| NFR-PERF-001 | Performance | Page/API response time | p95 < 500 ms at 100 concurrent users | Load test (k6/JMeter) | M |
| NFR-AVL-001 | Availability | Service uptime | 99.5% monthly, excl. planned maintenance | Uptime monitoring | M |
| NFR-SEC-001 | Security – AuthN | User authentication | SSO via {{IdP}} / MFA for admins | Config review + pen test | M |
| NFR-SEC-002 | Security – AuthZ | Role-based access | Users access only own data; admins all | Automated authz tests | M |
| NFR-SEC-003 | Security – Data | Encryption | TLS 1.2+ in transit; AES-256 at rest | Config scan | M |
| NFR-SEC-004 | Security – Audit | Audit log | All create/update/delete logged with user, time, before/after; retained {{1 year}} | Log inspection | M |
| NFR-PRV-001 | Privacy / Compliance | Personal data handling | Comply with {{PDPA/GDPR}}; data minimisation; deletion on request within {{30 days}} | Compliance checklist | M |
| NFR-SCL-001 | Scalability | Growth | Support {{2x}} users without redesign | Load test | S |
| NFR-REC-001 | Recoverability | Backup & restore | RPO ≤ {{24h}}, RTO ≤ {{4h}} | Restore drill | M |
| NFR-USA-001 | Usability / Accessibility | Accessibility | WCAG 2.1 AA for core flows | Automated a11y scan | S |
| NFR-CMP-001 | Compatibility | Browsers / devices | Latest 2 versions of Chrome, Edge, Safari; mobile ≥ 375px | Cross-browser test | M |
| NFR-OBS-001 | Observability | Monitoring & alerting | Errors > {{1%}} for 5 min alert on-call | Alert test | M |
| NFR-MNT-001 | Maintainability | Code quality | Unit test coverage ≥ {{70%}} on business logic; no critical static-analysis findings | CI report | S |

---

## 6. Data Requirements

| ID | Entity | Key Attributes | Classification | Retention | Owner |
|---|---|---|---|---|---|
| DATA-001 | {{Booking}} | {{id, room_id, user_id, start, end}} | Internal / Confidential / PII | {{2 years}} | {{Dept}} |

---

## 7. External Interfaces & Integrations

| ID | System | Direction | Protocol / Format | Frequency | Auth Method | Owner / Contact |
|---|---|---|---|---|---|---|
| INT-001 | {{e.g. Microsoft 365 Calendar}} | Out | REST / JSON | Real-time | OAuth 2.0 | {{IT team}} |

---

## 8. Constraints & Assumptions

| ID | Type | Statement | Impact if Wrong |
|---|---|---|---|
| CON-001 | Constraint | {{Must run on Azure, Southeast Asia region}} | |
| ASM-001 | Assumption | {{Customer provides SSO test accounts by sprint 1}} | {{Delays login stories}} |

---

## 9. Reporting (if any)

| ID | Report | Audience | Fields / Measures | Filters | Frequency | Format |
|---|---|---|---|---|---|---|
| RPT-001 | | | | | | |

---

## 10. Release Acceptance Criteria

The release is accepted when:
1. All **Must** requirements pass their acceptance tests in UAT.
2. No open Critical/High defects; Medium defects have an agreed fix date.
3. All **M** NFRs meet target with evidence attached.
4. Security scan reports show no unresolved Critical/High findings.
5. Runbook and handover documents delivered.

---

## 11. Glossary

| Term | Definition |
|---|---|
| | |

---

## 12. Sign-off

| Role | Name | Signature | Date |
|---|---|---|---|
| Customer Business Owner | | | |
| Customer IT / Security | | | |
| System Analyst | | | |
