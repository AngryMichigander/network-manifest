#!/usr/bin/env bash
#
# verify-network-footer.sh
#
# Verify that every site listed in a network manifest renders the
# AngryMichigander Network footer with a link to every other peer site.
#
# Usage:
#   ./scripts/verify-network-footer.sh                 # uses ./network.json
#   ./scripts/verify-network-footer.sh path/to/manifest.json
#   ./scripts/verify-network-footer.sh https://a.com https://b.com ...
#
# Requirements: bash, curl, jq, grep
#
# Exit code: 0 if every site has the network name string and all peer links;
#            non-zero otherwise (and the failing site/peer is printed).

set -euo pipefail

usage() {
  cat <<'USAGE'
verify-network-footer.sh — check that AngryMichigander Network member sites
render the shared footer correctly.

Usage:
  verify-network-footer.sh [manifest.json]
  verify-network-footer.sh <url> [<url> ...]

With no args, defaults to ./network.json.
USAGE
}

if [ "${1-}" = "-h" ] || [ "${1-}" = "--help" ]; then
  usage
  exit 0
fi

urls=""

if [ "$#" -eq 0 ]; then
  manifest="network.json"
  if [ ! -f "$manifest" ]; then
    echo "ERROR: $manifest not found and no URLs given" >&2
    exit 2
  fi
  urls=$(jq -r '.sites[].url' "$manifest")
elif [ "$#" -eq 1 ] && [ -f "$1" ]; then
  urls=$(jq -r '.sites[].url' "$1")
else
  for arg in "$@"; do
    urls+="$arg"$'\n'
  done
fi

if [ -z "${urls//[[:space:]]/}" ]; then
  echo "ERROR: no URLs to check" >&2
  exit 2
fi

fail=0

for site in $urls; do
  echo "checking: $site"
  if ! html=$(curl -sSL --fail "$site"); then
    echo "  FAIL: cannot fetch $site"
    fail=1
    continue
  fi

  if ! printf '%s' "$html" | grep -qF "AngryMichigander Network"; then
    echo "  FAIL: $site missing literal 'AngryMichigander Network'"
    fail=1
  fi

  for peer in $urls; do
    if [ "$peer" = "$site" ]; then
      continue
    fi
    if ! printf '%s' "$html" | grep -qF "href=\"$peer\""; then
      echo "  FAIL: $site missing peer link href=\"$peer\""
      fail=1
    fi
  done
done

if [ "$fail" -eq 0 ]; then
  echo "OK: all sites render the AngryMichigander Network footer with all peer links."
fi

exit "$fail"
