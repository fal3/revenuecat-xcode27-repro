#!/usr/bin/env bash
# Run one cell of the same diagnostic check used in CI.
set -euo pipefail

variant=${1:-}
platform=${2:-}
case "$variant/$platform" in
  control/iOS|control/macOS|fixed/iOS|fixed/macOS) ;;
  *) echo "Usage: $0 {control|fixed} {iOS|macOS}" >&2; exit 2 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root/$variant"
version=$(xcodebuild -version)
printf '%s\n' "$version"
if ! grep -Eq '^Xcode 27([.]|$)' <<<"$version"; then
  echo "Select Xcode 27 before running this check." >&2
  exit 1
fi

build=$(mktemp -d "${TMPDIR:-/tmp}/revenuecat-probe.XXXXXXXX")
trap 'rm -rf "$build"' EXIT
log="$build/build.log"
status=0
xcodebuild -scheme Probe -destination "generic/platform=$platform" \
  -derivedDataPath "$build/dd" CODE_SIGNING_ALLOWED=NO build >"$log" 2>&1 || status=$?

# Keep the exit code independent of how much diagnostic output was printed.
if ! grep -E 'error:|\*\* BUILD' "$log" | sort -u | tail -20; then
  tail -20 "$log"
fi

if [[ $variant == fixed ]]; then
  if [[ $status != 0 ]]; then
    echo "RevenueCat 5.91.0 and the pinned dependencies failed to build." >&2
    exit 1
  fi
  echo "PASS: the fixed package compiled on $platform."
elif [[ $status == 0 ]]; then
  echo "The 5.51.0 control unexpectedly compiled." >&2
  exit 1
elif ! grep -Eiq "(^|/)PaywallColor[.]swift:[0-9]+(:[0-9]+)?: error: invalid redeclaration of synthesized memberwise 'init\\(stringRepresentation:\\)'" "$log"; then
  echo "The control failed without the expected PaywallColor.swift diagnostic." >&2
  exit 1
else
  echo "PASS: 5.51.0 reproduced the PaywallColor.swift error on $platform."
fi
