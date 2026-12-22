> {{If SRS not Approved, line 1:}} **DRAFT — based on unapproved requirements v{{x.y}}**

# Solution Architecture — {{Project Name}}

| Field | Value |
|---|---|
| Based on | SRS v{{x.y}} ({{status}}), backlog generated {{date}} |
| Version | 0.1 |
| Status | Proposed |
| Architect | {{name / AI-assisted}} — reviewed by SA: *pending* |

---

## 1. Summary

{{2–4 sentences: what the system is, the chosen style, the hosting platform, and the key reason why.}}

---

## 2. Architecture Drivers

| ID | Source | Quality-Attribute Scenario (source → stimulus → response → measure) | Design Impact |
|---|---|---|---|
| DR-01 | NFR-PERF-### | {{N concurrent users run operation X → system responds → p95 < T ms}} | {{…}} |
| DR-02 | BRL-### | {{rule with architectural impact}} | |
| DR-03 | {{Q-### / AQ-###}} | {{No availability target stated}} | ⚠ Assumed (AQ-###) |

**Scale:** {{users per actor, peak concurrency, data volume per year}}

---

## 3. Context (C4 Level 1)

```mermaid
flowchart LR
  emp([Employee]) -->|HTTPS| sys[{{System}}]
  adm([Facility Admin]) -->|HTTPS| sys
  sys -->|OIDC| idp[{{Identity Provider}}]
```

---

## 4. Containers (C4 Level 2)

```mermaid
flowchart LR
  subgraph Internet / Corporate network
    user([User browser])
  end
  subgraph Cloud boundary
    web[Web app / API]
    job[Scheduler / Job]
    db[(Database)]
    kv[[Secrets store]]
    mon[[Monitoring]]
  end
  user -->|HTTPS| web
  web --> db
  job --> db
  web -.-> kv
  web -.-> mon
```

| Container | Technology | Responsibility | Serves (IDs) |
|---|---|---|---|
| | | | |

---

## 5. Components

| Component (inside container) | Responsibility | Stories | Key Rules Enforced |
|---|---|---|---|
| | | US-### | BRL-### |

---

## 6. Data Model

| Entity | Key Fields | Classification | Store | Encryption | Retention / Purge Mechanism | Source |
|---|---|---|---|---|---|---|
| | | | | | | DATA-### |

**Integrity rules enforced in the database:** {{constraint → BRL/DATA ID}}

---

## 7. Integrations

| INT | System | Protocol / Auth | Timeout | Retry | Failure Behaviour | Source / Q |
|---|---|---|---|---|---|---|
| | | | | | | |

---

## 8. Key Flows

### 8.1 {{Most important story}}
```mermaid
sequenceDiagram
  actor U as User
  participant W as Web/API
  participant D as DB
  U->>W: request
  W->>D: transaction
  D-->>W: result
  W-->>U: response
```

### 8.2 {{Background job / concurrency flow}}

---

## 9. Deployment View

| Environment | Purpose | Resources | Data | Access |
|---|---|---|---|---|
| dev | | | Synthetic | Delivery team |
| test/UAT | | | Synthetic / masked | Delivery team + customer testers |
| prod | | | Real | Restricted |

**Network & secrets:** {{private endpoints? where secrets live; who can deploy}}

---

## 10. Cross-Cutting Concerns

| Concern | Approach | Requirement / DoD |
|---|---|---|
| Authentication | | |
| Authorization (role + ownership) | | |
| Audit | | |
| Logging & monitoring | | |
| Error handling | | |
| Configuration & secrets | | |
| Time zone & clock | | |

---

## 11. NFR → Design Traceability

| NFR | Target | Tactic | Implemented By | Verified By |
|---|---|---|---|---|
| | | | | TC-### / DoD-## |

---

## 12. Decisions

| ADR | Decision | Status |
|---|---|---|
| ADR-001 | | Proposed |

---

## 13. Deliberately Not Included

| Item | Why Not |
|---|---|
| {{Component a reader might expect}} | {{Why no driver requires it (checklist §A)}} |

---

## 14. Architecture Questions

| AQ-ID | Question | Why It Matters | Options | Blocking? | Status |
|---|---|---|---|---|---|
| AQ-001 | | | | Y/N | Open |
