#!/usr/bin/env bash
# Source: Deploy Plan Step 5 ("pre-deploy check that the latest verification report is PASS for this commit"), checklist section E criterion 1,
#         docs/verification/VERIFY-*.md (output of /verify-against-requirements)
# PROVISIONAL: ADR-012 Proposed
# PROVISIONAL: ADR-015 Proposed
# NOT RUN, NOT VALIDATED. The check FAILS CLOSED: no report, no PASS, or a different commit all stop the release.
#
# KNOWN LIMITS (AQ-013):
#  - docs/verification/ is listed in .gitignore, so a normal checkout does not contain the reports.
#  - The report names the verified range in its "Target" row as (<base>…<head>); this script reads <head> from there. A squash or
#    merge commit has a different SHA, so the check will fail until the report records the released commit in a machine-readable line.
# Usage: check-verification.sh <commit sha being released>
set -euo pipefail
sha="${1:?usage: check-verification.sh <sha>}"

latest=""
latest_date=""
shopt -s nullglob
for f in docs/verification/VERIFY-*.md; do
  d="$(printf '%s' "$f" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$' | sed 's/\.md$//' || true)"
  [ -n "$d" ] || continue
  if [ -z "$latest_date" ] || [[ "$d" > "$latest_date" ]]; then latest_date="$d"; latest="$f"; fi
done

if [ -z "$latest" ]; then
  echo "::error::No docs/verification/VERIFY-*.md found in this checkout (AQ-013). The release is blocked."
  exit 1
fi
echo "Latest verification report: $latest (date $latest_date)"

verdict="$(tr -d '*' < "$latest" | grep -m1 -E '^Overall verdict:' || true)"
echo "Verdict line: ${verdict:-<none>}"
if ! printf '%s' "$verdict" | grep -qE '^Overall verdict: PASS($|[^A-Za-z])'; then
  echo "::error::The latest verification report is not PASS. The release is blocked (checklist E1)."
  exit 1
fi

# LC_ALL=C: match the ellipsis as bytes, independent of the runner's locale.
head_sha="$(LC_ALL=C grep -m1 '^| Target' "$latest" | LC_ALL=C sed -nE 's/.*(…|\.\.\.)([0-9a-f]{7,40})\).*/\2/p' | tail -n 1 || true)"
if [ -z "$head_sha" ]; then
  echo "::error::Cannot read the verified commit from the report's Target row (AQ-013). The release is blocked."
  exit 1
fi
case "$sha" in
  "$head_sha"*) echo "PASS: report verified commit $head_sha matches $sha" ;;
  *) echo "::error::Report verified $head_sha but the release is $sha. The release is blocked."; exit 1 ;;
esac
