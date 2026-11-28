#!/usr/bin/env bash
# CI test: both sites must be complete, the public site must not leak internal details,
# and the two sites must keep the same core content.
set -euo pipefail
fail() { echo "FAIL: $1"; exit 1; }

for f in public/index.html public/styles.css internal/index.html internal/styles.css; do
  [ -f "$f" ] || fail "missing $f"
done

grep -qi '<title>' public/index.html       || fail "public page has no <title>"
grep -q  'deploy-marker' public/index.html || fail "public page missing deploy-marker"

# Public site must never expose Tailscale IPs, internal DNS name or the internal hostname
if grep -Eiq '100\.[0-9]+\.[0-9]+\.[0-9]+|company-website\.internal|ubuntu-web' public/index.html; then
  fail "public/index.html contains internal details"
fi

# Internal site must be noindex and carry the internal status page
grep -qi 'noindex' internal/index.html        || fail "internal page missing noindex"
grep -q  'id="status"' internal/index.html    || fail "internal page missing status section"

# Same core content on both sites
for s in 'Northstar Managed IT' 'Directory &amp; Access' 'Private Networking' 'File Services' 'Web Delivery'; do
  grep -q "$s" public/index.html   || fail "public page missing: $s"
  grep -q "$s" internal/index.html || fail "internal page missing: $s"
done

echo "PASS: all site checks passed"
