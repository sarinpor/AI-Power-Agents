# ADR-005: Identity and access

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-02 (NFR-SEC-001, INT-001), DR-03 (NFR-SEC-002), CON: none, DR-12 |
| Supersedes | — |

## Context

Sign-in must use company SSO (Entra ID, OIDC, NFR-SEC-001) and no local login (AC-US010-05). Employees may act only on their own bookings and admins manage rooms (NFR-SEC-002), so each restricted action needs a server-side role check and an ownership check. Open points: where roles come from (Q-013), the Entra timeout and error behaviour (Q-012, blocking for US-010 verification), guest accounts (Q-013), session lifetime (no requirement, AQ-007), and which Entra claim is the "employee_id" (AQ-011). Q-012 sets parameter values (timeout, error text) rather than changing this decision, so it is handled in the integration spec rather than by blocking this ADR.

## Options

| Criterion | Option A: In-app OIDC (authorization code + PKCE), server-side encrypted cookie session, roles from Entra app roles | Option B: App Service built-in authentication ("Easy Auth") | Option C: SPA with MSAL tokens held in the browser |
|---|---|---|---|
| DR-02 Entra OIDC only | Yes | Yes | Yes |
| DR-03 role + ownership checks | In app code (needed under every option) | In app code, with identity headers from the platform | In API code |
| Testability (TC-034..038, configurable timeout per Q-012) | High: provider is in our code and can be stubbed | Lower: platform behaviour, harder local testing | Med |
| Token exposure | None in browser (HTTP-only cookie) | None in browser | Tokens in browser storage |
| Operating effort | Low | Low | Med |
| Cost tier | $ | $ | $ |
| Lock-in | Low | Med (platform feature) | Low |
| Delivery effort | Low–Med (standard library) | Low | Med |

## Recommendation

**Option A.**
- Single-tenant app registration. Validate issuer, audience, signature, expiry, nonce and state, and use PKCE.
- Create the session only after validation. The session is an HTTP-only, Secure, SameSite cookie with a rotated session ID at login.
- ⚠ Assumed (Q-013 option A): the Facility Admin role is an Entra app role carried in the token. Every authenticated tenant member (not guests) is an Employee. Admin-only endpoints and the daily booking view deny by default.
- Ownership is enforced in the data-access layer by always filtering bookings by the session user, never by a booker supplied in the request (AC-US002-06, AC-US003-04, AC-US004-05).
- The "employee_id" key is ⚠ Assumed to be the stable Entra object id (AQ-011).
- Session lifetime, idle timeout, logout and role-revocation lag have no requirement: values come from AQ-007.

**Revisit if:** the customer wants roles managed in an in-app list (Q-013 option B: add a small Admin table and UI), or a platform team mandates Easy Auth.

## Consequences

- Positive: no tokens in the browser; identity logic is testable; simple to explain.
- Negative / risks: authentication code is our responsibility (use a well-maintained library, not hand-rolled). Role changes in Entra apply at next sign-in or session refresh (T-027).
- Follow-up: Q-012, Q-013, AQ-007, AQ-008 (Entra test tenant and app registrations per environment), AQ-011.
