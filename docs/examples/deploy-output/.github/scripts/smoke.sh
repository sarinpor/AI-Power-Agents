#!/usr/bin/env bash
# Source: DoD-01, NFR-SEC-001, AC-US010-02 (TC-035): an unauthenticated request is redirected to Entra ID and no data is returned.
#         Deploy Plan Step 5 (smoke tests after every deployment, including negative checks).
# PROVISIONAL: ADR-005 Proposed
# PROVISIONAL: ADR-012 Proposed
# PROVISIONAL: ADR-015 Proposed
# NOT RUN, NOT VALIDATED: shellcheck is not installed; no application exists to test against (AQ-012).
#
# Usage: smoke.sh https://<host>
# Environment:
#   SMOKE_PROTECTED_PATHS   space-separated paths that must require a session. Owner to set once the application has routes (AQ-012).
#   ENTRA_AUTHORITY_HOST    host name the redirect must point to (set by the owner from the tenant's cloud, AQ-008).
# Prints status codes and headers only. It never prints response bodies, cookies or tokens.
set -euo pipefail

base="${1:?usage: smoke.sh https://host}"
paths="${SMOKE_PROTECTED_PATHS:-/}"
authority="${ENTRA_AUTHORITY_HOST:?set ENTRA_AUTHORITY_HOST (AQ-008)}"

case "$base" in https://*) ;; *) echo "::error::smoke test requires an https URL"; exit 1 ;; esac

fail=0
for p in $paths; do
  tmp="$(mktemp)"
  code="$(curl --silent --show-error --max-time 30 --max-redirs 0 --output /dev/null \
          --dump-header "$tmp" --write-out '%{http_code}' "${base%/}${p}" || true)"
  location="$(grep -i '^location:' "$tmp" | head -n 1 | tr -d '\r' || true)"
  rm -f "$tmp"

  case "$code" in
    301|302|303|307|308)
      if printf '%s' "$location" | grep -qi "https://${authority}/"; then
        echo "PASS ${p}: ${code}, redirected to the Entra authority host"
      else
        echo "::error::FAIL ${p}: ${code} but the redirect does not go to ${authority}"
        fail=1
      fi ;;
    *)
      echo "::error::FAIL ${p}: unauthenticated request returned ${code} (expected a redirect to sign-in, no data)"
      fail=1 ;;
  esac
done

exit "$fail"
