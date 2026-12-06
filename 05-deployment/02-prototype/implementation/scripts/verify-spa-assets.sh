#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
ROOT="${SPA_DIST_DIR:-/opt/b2bplatform/prototype/frontend/dist}"
[[ -d "$ROOT" ]] || { echo "SPA_VERIFY=BLOCKED: dist directory missing" >&2; exit 201; }
[[ -s "$ROOT/index.html" ]] || { echo "SPA_VERIFY=BLOCKED: index.html missing or empty" >&2; exit 202; }
[[ -s "$ROOT/SHA256SUMS" ]] || { echo "SPA_VERIFY=BLOCKED: signed-release SHA256SUMS manifest missing" >&2; exit 203; }
(
  cd "$ROOT"
  # SHA256SUMS is supplied with reviewed release artefacts, not generated during acceptance.
  sha256sum --check --status SHA256SUMS
) || { echo "SPA_VERIFY=FAIL: asset checksums mismatch" >&2; exit 204; }
grep -Eiq '<html|<div' "$ROOT/index.html" || { echo "SPA_VERIFY=FAIL: invalid SPA entrypoint" >&2; exit 205; }
echo "SPA_VERIFY=LOCAL_ASSETS_PASS"
echo "LIMITATION: local hashes cannot prove release provenance or client-side behavior."
echo "G-SPA also requires a separate HTTPS client-side test with trusted certificate, asset requests, API routing, SPA fallback and negative access cases."
